#!/usr/bin/env python3
"""merge-graph-entities.py — 지식 그래프 엔티티 병합 후처리

같은 개념이 파일마다 다른 노드 ID({파일명}_{개념})로 추출되어 그래프가
파편화되는 문제를 고친다: 정규화된 라벨(괄호 병기·기호 제거)이 같은 노드를
하나로 통합 → 재클러스터 → 산출물 3종(graph.json·GRAPH_REPORT.md·graph.html) 재생성.

- 결정적 연산 (LLM 불필요, 멱등 — 병합할 것이 없으면 산출물만 일관 재생성)
- /graphify-update 마지막 단계에서 자동 실행 (.claude/commands/graphify-update.md Step 8.5)
- 단독 실행: .venv/bin/python3 scripts/merge-graph-entities.py [프로젝트루트]
- 병합 전 그래프는 graphify-out/graph.json.bak-premerge 로 백업 (덮어씀)
- 커뮤니티 라벨은 최다 source_file 파일명 기반 (graphify-update.md Step 7 관례)

도입 근거: 2026-07-17 실측 — 병합으로 노드 736→694, 분리 컴포넌트 26→14,
루프 엔지니어링↔하네스 엔지니어링 경로 미연결→9홉 연결.
"""
import json
import re
import shutil
import sys
from collections import Counter
from pathlib import Path

import networkx as nx
from networkx.readwrite import json_graph

from graphify.analyze import god_nodes, surprising_connections, suggest_questions
from graphify.cluster import cluster, score_all
from graphify.export import to_html, to_json
from graphify.report import generate


def norm(label: str) -> str:
    s = re.sub(r"\([^)]*\)", " ", (label or "").lower())
    return re.sub(r"[^0-9a-z가-힣]+", "", s)


def main() -> int:
    root = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent
    out = root / "graphify-out"
    graph_path = out / "graph.json"
    if not graph_path.exists():
        print("graph.json 없음 — 병합 생략 (먼저 /graphify 또는 /graphify-update 실행)")
        return 0

    data = json.loads(graph_path.read_text())
    G = json_graph.node_link_graph(data, edges="links")
    before = (G.number_of_nodes(), G.number_of_edges(), nx.number_connected_components(G))

    # 1. 정규화 라벨 기준 그룹핑 → 최고 차수 노드를 정본으로 병합
    groups: dict[str, list] = {}
    for n in G.nodes():
        key = norm(G.nodes[n].get("label", ""))
        if len(key) >= 2:
            groups.setdefault(key, []).append(n)

    mapping: dict = {}
    merged_groups = 0
    for members in groups.values():
        if len(members) < 2:
            continue
        canonical = max(members, key=lambda n: G.degree(n))
        aliases = [G.nodes[m].get("label", m) for m in members if m != canonical]
        for m in members:
            if m != canonical:
                mapping[m] = canonical
        existing = G.nodes[canonical].get("aliases") or []
        G.nodes[canonical]["aliases"] = sorted(set(existing + aliases))[:10]
        merged_groups += 1

    if merged_groups:
        shutil.copy(graph_path, out / "graph.json.bak-premerge")

    G2 = nx.relabel_nodes(G, mapping, copy=True)
    G2.remove_edges_from(nx.selfloop_edges(G2))
    after = (G2.number_of_nodes(), G2.number_of_edges(), nx.number_connected_components(G2))

    # 2. 재클러스터 + 커뮤니티 라벨 (최다 source_file 파일명)
    communities = cluster(G2)
    cohesion = score_all(G2, communities)
    labels = {}
    for cid, members in communities.items():
        files = [G2.nodes[m].get("source_file", "") for m in members if G2.nodes[m].get("source_file")]
        labels[cid] = (
            Path(Counter(files).most_common(1)[0][0]).stem.replace("-", " ")[:40]
            if files else f"Community {cid}"
        )

    # 3. 산출물 3종 재생성 (병합 0건이어도 일관성 위해 재생성)
    gods = god_nodes(G2)
    surprises = surprising_connections(G2, communities)
    detection = {"total_files": 0, "total_words": 99999, "needs_graph": True, "warning": None,
                 "files": {"code": [], "document": [], "paper": []}}
    questions = suggest_questions(G2, communities, labels)
    report = generate(G2, communities, cohesion, labels, gods, surprises, detection,
                      {"input": 0, "output": 0}, "wiki", suggested_questions=questions)
    (out / "GRAPH_REPORT.md").write_text(report)
    to_json(G2, communities, str(graph_path), force=True)  # 병합은 의도된 노드 감소
    to_html(G2, communities, str(out / "graph.html"), community_labels=labels)

    print(f"[merge-graph-entities] 병합 {merged_groups}그룹: "
          f"노드 {before[0]}→{after[0]} · 엣지 {before[1]}→{after[1]} · "
          f"컴포넌트 {before[2]}→{after[2]} · 커뮤니티 {len(communities)}개")
    return 0


if __name__ == "__main__":
    sys.exit(main())
