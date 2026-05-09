# 编译设计实现赛工作区导航

日期：2026-05-06

这个工作区不是单一仓库，而是一个“主工程 + 历史工程 + 参考资料 + 规划文档 + 测试产物”的复合工作区。

如果后续还要继续接力优化，建议先从下面几个入口读起。

## 1. 当前主工程

- ARM 主工程：`compiler2026-arm/`
- 当前最重要的源码目录：`compiler2026-arm/src/`
- 当前最重要的文档目录：`compiler2026-arm/docs/`
- 当前最重要的性能证据目录：`compiler2026-arm/build/perf-work/`
- 当前 ARM 主线构建目录说明：`compiler2026-arm/build/README.md`

关键文档：

- `compiler2026-arm/docs/status/20260506_项目结构与优化总结.md`
- `compiler2026-arm/docs/status/20260506_整体优化资料更新与目录整理总总结.md`
- `compiler2026-arm/docs/roadmap/07_超越O2冲击O3_总规划与阅读清单.md`

## 2. 历史与对照工程

- RISC-V 旧主线：`compiler2026-riscv/`
- 练手工程：`practice/25赛题实战/`
- 历史归档：`archive/`

这些目录当前不应与 `compiler2026-arm/` 主线混改。

## 3. 参考资料

- 比赛相关资料：`reference/比赛相关信息/`
- 方案探讨与测试用例：`reference/方案探讨/`
- 华科参考工程：`reference/华科编译器/`

关键索引：

- `reference/比赛相关信息/20260506_资料状态与官方更新索引.md`

## 4. 已归位的关键文档

原先漂在根目录的关键文档已经开始归位，当前主要位置如下：

- `compiler2026-arm/docs/roadmap/optimization_analysis.md`
- `compiler2026-arm/docs/roadmap/optimization_implementation_checklist.md`
- `compiler2026-arm/docs/references/arm.md`
- `compiler2026-arm/docs/references/硬件级优化.txt`
- `archive/notes/arm2.md`
- `reference/huawei_kunpeng/华为优化方案.txt`
- `reference/compiler_papers/扩展阅读.txt`

这些文档的定位、优先级和后续整理方式，见：

- `工作区整理方案_20260506.md`

## 5. 工作区整理建议

整个工作区的结构整顿方案见：

- `工作区整理方案_20260506.md`

这份文件说明了：

- 当前真正混乱的目录在哪里
- 哪些资料已经过时
- 哪些文档应该迁移到 `compiler2026-arm/docs/`
- 哪些目录只应归档，不应再作为现行依据

补充说明：

- 根目录 `build/` 已经做了第一轮降噪，旧构建产物归档到 `archive/build_root_legacy_20260506/`
- `compiler2026-arm/build/` 已经将历史实验批次收拢到 `archive_20260506_experiments/`
