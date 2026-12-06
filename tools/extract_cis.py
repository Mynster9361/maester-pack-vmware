"""Extract CIS benchmark recommendations from a CIS PDF into JSON.

Usage: python tools/extract_cis.py <benchmark.pdf> <out.json>

Needs `pdftotext` (poppler) on PATH. The output is one object per recommendation with the
fields the pack generator renders into the test .md files.
"""
import json
import re
import subprocess
import sys

LABELS = [
    'Profile Applicability', 'Description', 'Rationale', 'Impact', 'Audit', 'Remediation',
    'Default Value', 'References', 'Additional Information', 'CIS Controls', 'MITRE ATT&CK Mappings',
]
LABEL_RE = re.compile(r'(?:(?<=\s)|^)(' + '|'.join(re.escape(l) for l in LABELS) + r'):')
HEADING_RE = re.compile(r'^(\d+(?:\.\d+)+)\s+(.*)$')
NOISE_RE = re.compile(r'^\s*(Internal Only - General|Page \d+)\s*$')


def pdf_text(path):
    return subprocess.run(['pdftotext', '-raw', path, '-'], capture_output=True, check=True).stdout.decode('utf-8', 'replace')


def clean_lines(text):
    lines = text.replace('\f', '\n').replace('•', '-').replace('�', '-').replace(' ', ' ').split('\n')
    return lines


def find_recommendations(lines):
    """Yields (start_line_index, number, title, page) for each recommendation heading."""
    pa_idx = [i for i, l in enumerate(lines) if l.startswith('Profile Applicability:')]
    out = []
    for i in pa_idx:
        # Walk back to the heading line, which may wrap over two or three lines.
        j = i - 1
        parts = []
        while j >= 0 and i - j <= 4:
            line = lines[j].strip()
            if not line or NOISE_RE.match(line):
                j -= 1
                continue
            parts.insert(0, line)
            if HEADING_RE.match(line):
                break
            j -= 1
        heading = ' '.join(parts)
        m = HEADING_RE.match(heading)
        if not m:
            raise ValueError(f'No heading before line {i}: {parts}')
        number, title = m.group(1), m.group(2).strip()
        # Page footer: the first "Page N" line after the heading is that page's footer.
        page = None
        for k in range(i, min(i + 400, len(lines))):
            pm = re.match(r'^\s*Page (\d+)\s*$', lines[k])
            if pm:
                page = int(pm.group(1))
                break
        out.append((j, i, number, title, page))
    return out


def split_sections(block):
    """Splits the text of one recommendation into its labelled sections."""
    sections = {}
    matches = list(LABEL_RE.finditer(block))
    for n, m in enumerate(matches):
        end = matches[n + 1].start() if n + 1 < len(matches) else len(block)
        label = m.group(1)
        body = block[m.end():end].strip()
        if label in sections:  # a label word used in running text; keep the first section
            sections[label] += ' ' + m.group(0) + ' ' + body
        else:
            sections[label] = body
    return sections


def tidy(text):
    if not text:
        return ''
    lines = [l.rstrip() for l in text.split('\n') if not NOISE_RE.match(l)]
    text = '\n'.join(lines)
    text = re.sub(r'\n{3,}', '\n\n', text)
    return text.strip()


def parse_references(text):
    """Returns the URLs of a References section. In -raw text a URL that wraps keeps its
    hyphen at the end of the line, and the next line continues it without a space."""
    urls = []
    for line in (l.strip() for l in text.split('\n')):
        if not line:
            continue
        tokens = line.split()
        # A line with a single token that is not a list number continues the previous URL.
        if urls and len(tokens) == 1 and not re.match(r'^\d+\.$', tokens[0]) and not tokens[0].startswith('http'):
            urls[-1] += tokens[0]
            continue
        for token in tokens:
            if token.startswith('http'):
                urls.append(token)
    return [u.rstrip('.,;)') for u in urls]


def parse(pdf):
    text = pdf_text(pdf)
    lines = clean_lines(text)
    recs = find_recommendations(lines)
    result = []
    for n, (head_idx, pa_idx, number, title, page) in enumerate(recs):
        end = recs[n + 1][0] if n + 1 < len(recs) else len(lines)
        # Stop at the appendix for the last recommendation.
        block_lines = lines[pa_idx:end]
        for k, l in enumerate(block_lines):
            if l.startswith('Appendix: Summary Table') or l.startswith('Appendix: CIS Controls'):
                block_lines = block_lines[:k]
                break
        block = '\n'.join(block_lines)
        sec = split_sections(block)
        am = re.search(r'\((Manual|Automated)\)\s*$', title)
        assessment = am.group(1) if am else None
        clean_title = re.sub(r'\s*\((Manual|Automated)\)\s*$', '', title).strip()
        clean_title = re.sub(r'^\(', '', clean_title)  # 2.4 has a stray "(" in the CIS title
        profile = tidy(sec.get('Profile Applicability', ''))
        levels = sorted(set(re.findall(r'\(L(\d)\)', profile)))
        refs = parse_references(tidy(sec.get('References', '')))
        result.append({
            'Number': number,
            'Title': clean_title,
            'Assessment': assessment,
            'Level': int(levels[0]) if levels else 1,
            'Profile': profile,
            'Page': page,
            'Description': tidy(sec.get('Description', '')),
            'Rationale': tidy(sec.get('Rationale', '')),
            'Impact': tidy(sec.get('Impact', '')),
            'Audit': tidy(sec.get('Audit', '')),
            'Remediation': tidy(sec.get('Remediation', '')),
            'DefaultValue': tidy(sec.get('Default Value', '')),
            'AdditionalInformation': tidy(sec.get('Additional Information', '')),
            'References': refs,
        })
    return result


INDEX_FIELDS = ('Number', 'Title', 'Assessment', 'Level', 'Profile', 'Page', 'References')


def index_of(data):
    """The facts the packs are built from: no text of the benchmark, only each recommendation's number, title,
    assessment, level, profile, page and reference links."""
    out = []
    for rec in data:
        entry = {k: rec[k] for k in INDEX_FIELDS}
        entry['Profile'] = [re.sub(r'^[-\s]+', '', p).strip() for p in rec['Profile'].split('\n') if p.strip()]
        out.append(entry)
    return out


if __name__ == '__main__':
    # Usage: python tools/extract_cis.py <benchmark.pdf> <index.json> [<full.json>]
    # The index is committed. The full extraction holds the benchmark's text, which CIS does not allow to be
    # published: write it only for local reference, to a git-ignored path.
    data = parse(sys.argv[1])
    with open(sys.argv[2], 'w', encoding='utf-8') as f:
        json.dump(index_of(data), f, indent=2, ensure_ascii=False)
        f.write('\n')
    print(f'{len(data)} recommendations -> {sys.argv[2]}')
    if len(sys.argv) > 3:
        with open(sys.argv[3], 'w', encoding='utf-8') as f:
            json.dump(data, f, indent=2, ensure_ascii=False)
        print(f'full extraction (local only) -> {sys.argv[3]}')
