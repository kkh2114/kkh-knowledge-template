---
description: wiki/ 지식 그래프 증분 갱신 (캐시 활용 · 신규 파일만 재추출)
allowed-tools: Bash, Read, Write, Agent
---

# /graphify-update

`wiki/` 폴더를 대상으로 graphify 파이프라인을 실행한다.  
캐시(`graphify-out/cache/`)를 확인해 **변경/신규 파일만 재추출**하고, 나머지는 캐시에서 병합한다.  
출력: `graphify-out/graph.html` · `graphify-out/graph.json` · `graphify-out/GRAPH_REPORT.md`

---

## Step 1 — graphify 설치 확인 + Python 경로 고정

```bash
GRAPHIFY_BIN=$(which graphify 2>/dev/null)
if [ -n "$GRAPHIFY_BIN" ]; then
    PYTHON=$(head -1 "$GRAPHIFY_BIN" | tr -d '#!')
    case "$PYTHON" in
        *[!a-zA-Z0-9/_.-]*) PYTHON="python3" ;;
    esac
else
    PYTHON="python3"
fi
"$PYTHON" -c "import graphify" 2>/dev/null \
    || "$PYTHON" -m pip install graphifyy -q 2>/dev/null \
    || "$PYTHON" -m pip install graphifyy -q --break-system-packages 2>&1 | tail -3
mkdir -p graphify-out
"$PYTHON" -c "import sys; open('graphify-out/.graphify_python', 'w').write(sys.executable)"
```

설치가 성공하면 다음 단계로 즉시 진행.

---

## Step 2 — wiki/ 파일 탐지

```python
import json
from graphify.detect import detect
from pathlib import Path
result = detect(Path('wiki'))
Path('graphify-out/.graphify_detect.json').write_text(json.dumps(result))
```

`$(cat graphify-out/.graphify_python) -c "..."` 형태로 실행.  
결과를 사용자에게 보여줄 때는 아래 형식으로 요약 출력:

```
Corpus: X files · ~Y words
  docs:  N files (.md ...)
```

- `total_files == 0` → 중단: "wiki/ 에 파일 없음"
- `total_files > 200` 또는 `total_words > 2,000,000` → 상위 5개 하위 폴더 목록 제시 후 사용자 선택 대기

---

## Step 3 — 캐시 점검 (핵심 최적화)

```python
import json
from graphify.cache import check_semantic_cache
from pathlib import Path

detect = json.loads(Path('graphify-out/.graphify_detect.json').read_text())
all_files = [f for files in detect['files'].values() for f in files]

cached_nodes, cached_edges, cached_hyperedges, uncached = check_semantic_cache(all_files)

if cached_nodes or cached_edges or cached_hyperedges:
    Path('graphify-out/.graphify_cached.json').write_text(
        json.dumps({'nodes': cached_nodes, 'edges': cached_edges, 'hyperedges': cached_hyperedges})
    )
Path('graphify-out/.graphify_uncached.txt').write_text('\n'.join(uncached))
print(f'Cache: {len(all_files)-len(uncached)} hit, {len(uncached)} need extraction')
```

`uncached` 가 0이면 Step 4 건너뛰고 Step 5로 직행.

---

## Step 4 — 의미 추출 (신규/변경 파일만, 서브에이전트 병렬 실행)

`graphify-out/.graphify_uncached.txt` 에서 파일 목록 로드.  
**청크 크기 20–25**로 분할. 각 이미지는 독립 청크.

청크 수 추정 후 출력:
```
Semantic extraction: ~N files → X agents, estimated ~Ys
```

### 서브에이전트 프롬프트 (청크당 1개, 동일 응답에서 병렬 호출)

`Agent` 툴로 `subagent_type="general-purpose"` 지정. **절대 Explore 사용 금지** (읽기 전용이라 청크 파일을 디스크에 저장 불가).

각 서브에이전트에게 전달할 내용:

```
You are a graphify extraction subagent. Read the files listed and extract a knowledge graph fragment.
Output ONLY valid JSON — no explanation, no markdown fences, no preamble.

Base directory: <프로젝트 루트 절대경로로 치환 (pwd 결과)>

Files (chunk CHUNK_NUM of TOTAL_CHUNKS):
FILE_LIST

Rules:
- EXTRACTED: 소스에서 명시적인 관계 (위키링크, 인용, "참고: §X")
- INFERRED: 합리적 추론 (공유 개념, 묵시적 의존)
- AMBIGUOUS: 불확실 — 생략 말고 플래그

Doc 파일: 명명 개념, 엔티티, 인용 추출. 의사결정 이유(WHY)를 설명하는 섹션은
  rationale 노드로 추출하고 `rationale_for` 엣지로 대상 개념에 연결.

Semantic similarity: 구조적 연결 없이 같은 문제를 해결하거나 같은 아이디어를 표현하는
  두 개념이 있으면 `semantically_similar_to` 엣지 추가 (INFERRED, confidence_score 0.6-0.95).

Hyperedges: 3개 이상 노드가 쌍별 엣지로 포착되지 않는 집합 관계에 참여하면 추가.
  최대 3개/청크.

YAML frontmatter의 source_url, captured_at, author, contributor 필드를
  해당 파일의 모든 노드에 복사.

confidence_score 필수 (절대 생략/0.5 기본값 사용 금지):
- EXTRACTED: 1.0
- INFERRED: 각 엣지별 개별 판단 (0.6-0.9)
- AMBIGUOUS: 0.1-0.3

Node ID: {파일명_확장자제거}_{엔티티명} 형태, 소문자+[a-z0-9_]만 사용.

추출 완료 후 결과 JSON을 반드시 아래 경로에 Write 툴로 저장:
<프로젝트 루트 절대경로>/graphify-out/.graphify_chunk_NN.json
(NN은 두 자리 청크 번호, 예: 01, 02)

출력 JSON 스키마:
{"nodes":[{"id":"...","label":"...","file_type":"document","source_file":"...","source_location":null,"source_url":null,"captured_at":null,"author":null,"contributor":null}],"edges":[{"source":"...","target":"...","relation":"...","confidence":"EXTRACTED|INFERRED|AMBIGUOUS","confidence_score":1.0,"source_file":"...","source_location":null,"weight":1.0}],"hyperedges":[{"id":"...","label":"...","nodes":["..."],"relation":"...","confidence":"EXTRACTED|INFERRED","confidence_score":0.75,"source_file":"..."}],"input_tokens":0,"output_tokens":0}
```

### 청크 파일 수집 및 검증

모든 서브에이전트 완료 후:
- `graphify-out/.graphify_chunk_NN.json` 존재 여부 확인
- 파일 누락 시 경고: "chunk N 누락 — 서브에이전트가 읽기 전용으로 실행되었을 수 있음. Explore 대신 general-purpose 를 사용해야 함"
- 절반 이상 누락 시 중단 후 사용자에게 알림

청크 병합 → `graphify-out/.graphify_semantic_new.json`:

```python
import json
from pathlib import Path
import glob

all_nodes, all_edges, all_hyperedges = [], [], []
for chunk_file in sorted(glob.glob('graphify-out/.graphify_chunk_*.json')):
    data = json.loads(Path(chunk_file).read_text())
    all_nodes.extend(data.get('nodes', []))
    all_edges.extend(data.get('edges', []))
    all_hyperedges.extend(data.get('hyperedges', []))

Path('graphify-out/.graphify_semantic_new.json').write_text(
    json.dumps({'nodes': all_nodes, 'edges': all_edges, 'hyperedges': all_hyperedges})
)
```

---

## Step 5 — 캐시 저장 + 최종 병합

```python
import json
from graphify.cache import save_semantic_cache
from pathlib import Path

new = json.loads(Path('graphify-out/.graphify_semantic_new.json').read_text()) \
    if Path('graphify-out/.graphify_semantic_new.json').exists() \
    else {'nodes':[],'edges':[],'hyperedges':[]}
save_semantic_cache(new.get('nodes',[]), new.get('edges',[]), new.get('hyperedges',[]))

cached = json.loads(Path('graphify-out/.graphify_cached.json').read_text()) \
    if Path('graphify-out/.graphify_cached.json').exists() \
    else {'nodes':[],'edges':[],'hyperedges':[]}

all_nodes = cached['nodes'] + new.get('nodes', [])
all_edges = cached['edges'] + new.get('edges', [])
all_hyperedges = cached.get('hyperedges', []) + new.get('hyperedges', [])

seen = set()
deduped = [n for n in all_nodes if n['id'] not in seen and not seen.add(n['id'])]

Path('graphify-out/.graphify_raw.json').write_text(
    json.dumps({'nodes': deduped, 'edges': all_edges, 'hyperedges': all_hyperedges}, indent=2)
)
```

---

## Step 6 — 그래프 빌드 + 커뮤니티 탐지

```python
import json, networkx as nx
from graphify.build import build_from_json
from graphify.cluster import cluster, score_all
from pathlib import Path

raw = json.loads(Path('graphify-out/.graphify_raw.json').read_text())
G = build_from_json(raw)

communities = cluster(G)
try:
    cohesion = score_all(G, communities)
except Exception:
    cohesion = {k: 0.0 for k in communities}
```

---

## Step 7 — 커뮤니티 자동 라벨링

각 커뮤니티에서 가장 많이 등장하는 `source_file` 파일명(확장자·하이픈 제거)을 라벨로 사용:

```python
from collections import Counter

community_labels = {}
for cid, members in communities.items():
    files = [G.nodes[m].get('source_file','') for m in members if G.nodes.get(m,{}).get('source_file')]
    if files:
        top_file = Counter(files).most_common(1)[0][0]
        community_labels[cid] = top_file.split('/')[-1].replace('.md','').replace('-',' ')
    else:
        community_labels[cid] = f'Community {cid}'
```

---

## Step 8 — 출력 생성 (3종)

```python
from graphify.analyze import god_nodes, surprising_connections, suggest_questions
from graphify.export import to_html, to_json
from graphify.report import generate

god_node_list   = god_nodes(G, top_n=10)
surprise_list   = surprising_connections(G, communities, top_n=5)
questions       = suggest_questions(G, communities, community_labels, top_n=7)
detection_result = json.loads(Path('graphify-out/.graphify_detect.json').read_text())
token_cost       = {'input': 0, 'output': 0, 'total': 0}

to_html(G, communities, 'graphify-out/graph.html', community_labels)
to_json(G, communities, 'graphify-out/graph.json')

report_text = generate(
    G, communities, cohesion, community_labels,
    god_node_list, surprise_list, detection_result, token_cost, '.', questions
)
Path('graphify-out/GRAPH_REPORT.md').write_text(report_text)
```

---

## Step 8.5 — 엔티티 병합 후처리 (자동, 필수)

같은 개념이 파일마다 다른 노드 ID로 추출되는 파편화를 통합한다.
결정적 연산(LLM 불필요)이며 멱등이다. 산출물 3종을 병합 기준으로 재생성한다.

```bash
"$(cat graphify-out/.graphify_python)" scripts/merge-graph-entities.py "$(pwd)"
```

- 병합 전 그래프는 `graphify-out/graph.json.bak-premerge` 에 자동 백업
- 출력된 병합 통계(노드·컴포넌트 감소)를 Step 9 보고에 포함

---

## Step 9 — 결과 보고 + changelog 기록 제안

사용자에게 다음 형식으로 최종 요약:

```
graphify-update 완료 (YYYY-MM-DD)
  노드: N개 · 엣지: E개 · 커뮤니티: C개
  God Node: <가장 연결 많은 노드> (N edges)
  출력:
    graphify-out/graph.html    — 인터랙티브 시각화
    graphify-out/graph.json    — GraphRAG 쿼리용
    graphify-out/GRAPH_REPORT.md — 분석 보고서
```

그 후 `_changelog/YYYY-MM-DD.md` 에 아래 엔트리 추가를 **제안** (자동 기록 금지, 사용자 확인 후 기록):

```markdown
## graphify-update (HH:MM)
- 노드: N개 · 엣지: E개 · 커뮤니티: C개
- God Node: <이름>
- 신규 추출: X파일, 캐시 히트: Y파일
```

---

## 금지 사항

- wiki/ 파일 수정·삭제 금지 (read-only 소스)
- MCP 서버에 그래프 데이터 저장 금지 (CLAUDE.md §4)
- 서브에이전트에 `Explore` 타입 사용 금지 (디스크 쓰기 불가)
- `graphify-out/` 외부에 중간 파일 생성 금지
