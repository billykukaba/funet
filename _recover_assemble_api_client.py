#!/usr/bin/env python3
"""Re-assemble JarvisApiClient preferring real recovered public+helper methods."""
from __future__ import annotations

import json
import re
from pathlib import Path

ROOT = Path(r"C:\Users\dev_prl_pro\.cursor\projects\c-Users-dev-prl-pro-funet\agent-transcripts")
OUT = Path(r"C:\Users\dev_prl_pro\funet\_recover_from_transcript")
CLIENT = Path(r"C:\Users\dev_prl_pro\funet\lib\core\jarvis\client\jarvis_client.dart")
DEST = Path(r"C:\Users\dev_prl_pro\funet\lib\core\jarvis\jarvis_api_client.dart")

api_needed = sorted(set(re.findall(r"_api\.([A-Za-z_][a-zA-Z0-9_]*)\s*\(", CLIENT.read_text(encoding="utf-8"))))
method_impls: dict[str, str] = {}


def is_api_style(body: str) -> bool:
    if "_api." in body:
        return False
    if "setState" in body or "MockData" in body or "JarvisClient(" in body:
        return False
    # UI widgets sometimes use mounted — reject those
    if "if (!mounted)" in body or "widget." in body:
        return False
    return any(
        tok in body
        for tok in (
            "_uri(",
            "http.",
            "_post",
            "_sendChatPath",
            "jsonEncode",
            "jsonDecode",
            "pingPath(",
        )
    )


for jsonl in ROOT.rglob("*.jsonl"):
    with jsonl.open("r", encoding="utf-8", errors="replace") as f:
        for line in f:
            if "Future<" not in line:
                continue
            try:
                obj = json.loads(line)
            except Exception:
                continue
            content = (obj.get("message") or {}).get("content")
            if not isinstance(content, list):
                continue
            for part in content:
                if not isinstance(part, dict):
                    continue
                inp = part.get("input") or {}
                path = str(inp.get("path") or "")
                # Prefer payloads that touch jarvis_api_client, but also any /v1/jarvis posts
                for key in ("contents", "new_string"):
                    text = inp.get(key) or ""
                    if "Future<" not in text:
                        continue
                    if (
                        "jarvis_api_client" not in path.replace("\\", "/")
                        and "_postAssistant" not in text
                        and "_postCreator" not in text
                        and "/v1/jarvis/" not in text
                    ):
                        continue
                    for m in re.finditer(
                        r"  Future<[^>]+>\s+([a-zA-Z_][a-zA-Z0-9_]*)\s*\([^;]*?\)\s*(?:async\s*)?\{[\s\S]*?\n  \}",
                        text,
                    ):
                        name = m.group(1)
                        body = m.group(0)
                        if not is_api_style(body):
                            continue
                        if name not in method_impls or len(body) > len(method_impls[name]):
                            method_impls[name] = body
                    for m in re.finditer(
                        r"  Future<[^>]+>\s+([a-zA-Z_][a-zA-Z0-9_]*)\s*\([^;]*?\)\s*=>[^;]+;",
                        text,
                    ):
                        name = m.group(1)
                        body = m.group(0)
                        if "_api." in body:
                            continue
                        method_impls.setdefault(name, body)

# Core snippet
largest = (OUT / "sendTurnV1_largest.txt").read_text(encoding="utf-8")
for m in re.finditer(
    r"  Future<[^>]+>\s+([a-zA-Z_][a-zA-Z0-9_]*)\s*\([^;]*?\)\s*(?:async\s*)?\{[\s\S]*?\n  \}",
    largest,
):
    name, body = m.group(1), m.group(0)
    if name not in method_impls or len(body) > len(method_impls[name]):
        method_impls[name] = body
for m in re.finditer(
    r"  Future<[^>]+>\s+([a-zA-Z_][a-zA-Z0-9_]*)\s*\([^;]*?\)\s*=>[^;]+;",
    largest,
):
    method_impls.setdefault(m.group(1), m.group(0))

print(f"recovered api-style: {len(method_impls)}")
print(f"needed covered: {sum(1 for m in api_needed if m in method_impls)} / {len(api_needed)}")
missing = [m for m in api_needed if m not in method_impls]
print(f"missing: {len(missing)}")

# Parse client signatures for stubs
client_src = CLIENT.read_text(encoding="utf-8")
sigs = {}
for m in re.finditer(
    r"  Future<([^>]+)>\s+([a-zA-Z_][a-zA-Z0-9_]*)\s*\((.*?)\)\s*(?:async\s*)?\{",
    client_src,
    re.S,
):
    sigs[m.group(2)] = (m.group(1), m.group(3).strip())


def indent_params(params: str) -> str:
    if not params.strip():
        return ""
    parts, depth, cur = [], 0, []
    for ch in params:
        if ch in "<({[":
            depth += 1
        elif ch in ">)}]":
            depth = max(0, depth - 1)
        if ch == "," and depth == 0:
            parts.append("".join(cur).strip())
            cur = []
        else:
            cur.append(ch)
    if cur:
        parts.append("".join(cur).strip())
    return "\n".join(f"    {p}," for p in parts if p)


def param_names(params: str) -> list[str]:
    names = re.findall(
        r"(?:required\s+)?(?:[\w<>,\s\?]+\s+)([a-zA-Z_][a-zA-Z0-9_]*)\s*(?:=|,|$)",
        params,
    )
    skip = {"String", "bool", "int", "double", "dynamic", "Map", "List", "required", "num"}
    return [n for n in names if n not in skip]


def guess_path(name: str) -> str:
    rules = [
        ("creatorPublishAssist", "/v1/jarvis/creator/publish-assist"),
        ("creatorCaption", "/v1/jarvis/creator/caption"),
        ("creatorHashtags", "/v1/jarvis/creator/hashtags"),
        ("creatorFeedback", "/v1/jarvis/creator/feedback"),
        ("postMemoryEvent", "/v1/jarvis/memory/event"),
        ("getMemoryContext", "/v1/jarvis/memory/context"),
        ("deleteMemory", "/v1/jarvis/memory"),
        ("searchMemory", "/v1/jarvis/memory/search"),
        ("listMemoryItems", "/v1/jarvis/memory/items"),
        ("forgetMemoryItem", "/v1/jarvis/memory/forget"),
        ("memoryAssist", "/v1/jarvis/memory/assist"),
        ("startVoiceSession", "/v1/jarvis/voice/session/start"),
        ("stopVoiceSession", "/v1/jarvis/voice/session/stop"),
        ("getVoiceSession", "/v1/jarvis/voice/session"),
        ("checkWakeWord", "/v1/jarvis/voice/wake"),
        ("sendVoiceUtterance", "/v1/jarvis/voice/utterance"),
        ("fetchActionCatalog", "/v1/jarvis/actions/catalog"),
        ("resolveAction", "/v1/jarvis/actions/resolve"),
        ("reportActionResult", "/v1/jarvis/actions/result"),
    ]
    for n, p in rules:
        if name == n:
            return p
    prefixes = [
        ("understandingFusion", "/v1/jarvis/understanding-fusion"),
        ("missionOrchestration", "/v1/jarvis/mission-orchestration"),
        ("situationalReasoning", "/v1/jarvis/situational-reasoning"),
        ("knowledgeSynthesis", "/v1/jarvis/knowledge-synthesis"),
        ("knowledgeGraph", "/v1/jarvis/knowledge-graph"),
        ("strategicPlanning", "/v1/jarvis/strategic-planning"),
        ("causalReasoning", "/v1/jarvis/causal-reasoning"),
        ("universalResearch", "/v1/jarvis/universal-research"),
        ("scenarioSimulation", "/v1/jarvis/scenario-simulation"),
        ("deepReasoning", "/v1/jarvis/deep-reasoning"),
        ("worldModel", "/v1/jarvis/world-model"),
        ("userModel", "/v1/jarvis/user-model"),
        ("selfHealing", "/v1/jarvis/self-healing"),
        ("representative", "/v1/jarvis/representative"),
        ("multilingual", "/v1/jarvis/multilingual"),
        ("understanding", "/v1/jarvis/understanding"),
        ("anticipation", "/v1/jarvis/anticipation"),
        ("orchestrate", "/v1/jarvis/orchestrate"),
        ("prediction", "/v1/jarvis/prediction"),
        ("predictive", "/v1/jarvis/predictive"),
        ("correction", "/v1/jarvis/correction"),
        ("distributed", "/v1/jarvis/distributed"),
        ("situational", "/v1/jarvis/situational"),
        ("proactive", "/v1/jarvis/proactive"),
        ("multimodal", "/v1/jarvis/multimodal"),
        ("resilience", "/v1/jarvis/resilience"),
        ("evolution", "/v1/jarvis/evolution"),
        ("relational", "/v1/jarvis/relational"),
        ("simulation", "/v1/jarvis/simulation"),
        ("decision", "/v1/jarvis/decision"),
        ("learning", "/v1/jarvis/learning"),
        ("semantic", "/v1/jarvis/semantic"),
        ("optimize", "/v1/jarvis/optimize"),
        ("creative", "/v1/jarvis/creative"),
        ("research", "/v1/jarvis/research"),
        ("mission", "/v1/jarvis/mission"),
        ("creator", "/v1/jarvis/creator"),
        ("fusion", "/v1/jarvis/fusion"),
        ("social", "/v1/jarvis/social"),
        ("vision", "/v1/jarvis/vision"),
        ("goals", "/v1/jarvis/goals"),
        ("trust", "/v1/jarvis/trust"),
        ("intent", "/v1/jarvis/intent"),
        ("health", "/v1/jarvis/health"),
    ]
    for pref, base in prefixes:
        if name.startswith(pref):
            rest = name[len(pref) :]
            if not rest:
                return base
            kebab = re.sub(r"([a-z0-9])([A-Z])", r"\1-\2", rest).lower()
            return f"{base}/{kebab}"
    kebab = re.sub(r"([a-z0-9])([A-Z])", r"\1-\2", name).lower()
    return f"/v1/jarvis/{kebab}"


def stub_for(name: str) -> str:
    ret, params = sigs.get(name, ("Map<String, dynamic>?", "required String userId"))
    names = param_names(params)
    body_fields = ", ".join(f"'{n}': {n}" for n in names)
    path = guess_path(name)
    pblock = indent_params(params)
    if ret == "bool":
        return f"""  Future<bool> {name}({{
{pblock}
  }}) async {{
    try {{
      final response = await http
          .post(
            _uri('{path}'),
            headers: const {{'Content-Type': 'application/json'}},
            body: jsonEncode({{{body_fields}}}),
          )
          .timeout(const Duration(seconds: 15));
      return response.statusCode >= 200 && response.statusCode < 300;
    }} catch (_) {{
      return false;
    }}
  }}"""
    if ret.startswith("List<"):
        return f"""  Future<{ret}> {name}({{
{pblock}
  }}) async {{
    try {{
      final response = await http
          .post(
            _uri('{path}'),
            headers: const {{'Content-Type': 'application/json'}},
            body: jsonEncode({{{body_fields}}}),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) {{
        final decoded = jsonDecode(response.body);
        if (decoded is List) {{
          return decoded
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }}
        if (decoded is Map && decoded['items'] is List) {{
          return (decoded['items'] as List)
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }}
      }}
    }} catch (_) {{}}
    return const [];
  }}"""
    if ret.startswith("Map<") or ret.endswith("?"):
        # Map? or nullable
        if ret.startswith("Map"):
            return f"""  Future<Map<String, dynamic>?> {name}({{
{pblock}
  }}) async {{
    try {{
      final response = await http
          .post(
            _uri('{path}'),
            headers: const {{'Content-Type': 'application/json'}},
            body: jsonEncode({{{body_fields}}}),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) {{
        return jsonDecode(response.body) as Map<String, dynamic>;
      }}
    }} catch (_) {{}}
    return null;
  }}"""
    return f"""  Future<{ret}> {name}({{
{pblock}
  }}) async {{
    try {{
      final response = await http
          .post(
            _uri('{path}'),
            headers: const {{'Content-Type': 'application/json'}},
            body: jsonEncode({{{body_fields}}}),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) {{
        return {ret}.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }}
    }} catch (_) {{}}
    return {ret}.fromJson(const <String, dynamic>{{}});
  }}"""


for name in api_needed:
    if name not in method_impls:
        method_impls[name] = stub_for(name)

header = '''import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:funet/core/jarvis/jarvis_models.dart';
import 'package:funet/core/network/funet_api_endpoints.dart';
import 'package:funet/core/voice/voice_pipeline_log.dart';

/// HTTP client for Jarvis Core — commands, assistant, chat, and domain assists.
class JarvisApiClient {
  const JarvisApiClient({this.baseUrl});

  final String? baseUrl;

  /// Conservé pour compatibilité CLI / tests.
  static String get defaultBaseUrl => FunetApiEndpoints.jarvisBaseUrl;

  String get _base => baseUrl ?? FunetApiEndpoints.jarvisBaseUrl;

  Uri _uri(String path) => Uri.parse('$_base$path');
'''

core_order = [
    "pingHealth",
    "pingPath",
    "sendCommand",
    "sendAssistant",
    "sendCore",
    "sendTurnV1",
    "sendChat",
    "sendChatV1",
    "_sendChatPath",
    "_postAssistant",
]
ordered = []
for n in core_order:
    if n in method_impls:
        ordered.append(n)
for n in sorted(method_impls):
    if n not in ordered:
        ordered.append(n)

parts = [header]
for n in ordered:
    parts.append(method_impls[n])
    parts.append("")
parts.append("}\n")
text = "\n".join(parts)
DEST.write_text(text, encoding="utf-8")
print(f"Wrote {DEST} ({len(text)} chars, {len(ordered)} members)")
print("covered needed:", all(m in method_impls for m in api_needed))
print("real (non-stub) needed:", sum(1 for m in api_needed if m in method_impls and "fromJson(const <String, dynamic>{})" not in method_impls[m] and "/stub/" not in method_impls[m]))
