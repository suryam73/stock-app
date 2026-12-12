@AGENTS.md

# Claude Code notes
- Use plan mode for Phase 0 and wait for my approval before editing files.
- If sub-agents are available, use separate agents for: architecture, database and sync, business logic, UI, QA. Give each agent a clear set of files and do not let them overwrite each other.
- End every phase with an independent review agent that checks the money flows (sell, return, pay later, sync) and fixes what it finds.
- Run dart format, flutter analyze and tests yourself before reporting. Paste real command results in the report.
