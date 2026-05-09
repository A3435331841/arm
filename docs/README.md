# Compiler2026 ARM Docs

This directory records planning, status, prompts, and implementation notes for
the SysY2022-to-AArch64 compiler.

Layout:

- `spec/`: contest statement extracts and hard requirements.
- `roadmap/`: phase plans and role-specific construction manuals.
- `status/`: verified phase results and current risks.
- `prompts/`: AI execution prompts used for staged implementation.
- `references/`: project-internal reference materials worth frequent lookup.

Current key files:

- `status/phase2_status.md`: Phase 2 final state, latest functional/performance results, and remaining risks.
- `status/phase3_status.md`: Phase 3 current implementation status and validation snapshots.
- `status/phase4_status.md`: Phase 4 vectorization status, current validation result, and promotion gate.
- `status/performance_coverage.md`: per-benchmark optimization coverage and current Phase 4 spot-check notes.
- `status/20260506_整体优化资料更新与目录整理总总结.md`: combined summary of implemented optimizations, material refresh, and workspace cleanup status.
- `prompts/phase3_ai_prompt.md`: detailed execution prompt for the next AI agent.
- `prompts/phase4_ai_prompt.md`: detailed Phase 4 execution prompt.
- `prompts/phase4_handoff_prompt.md`: focused continuation prompt for the Phase 4 vectorization work.
- `references/arm.md`: long-form ARM/AArch64 optimization playbook.
