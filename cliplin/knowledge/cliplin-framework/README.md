# cliplin-framework

Built-in knowledge package for the Cliplin framework. Contains the foundational ADRs that every Cliplin project needs indexed in the context store.

## Contents

```
cliplin-framework/
└── docs/
    └── adrs/
        ├── 000-cliplin-framework.md    # Framework overview, four pillars, operational model
        ├── 001-ts4-format.md           # TS4 format and usage (deprecated; prefer TDR)
        ├── 002-ui-intent-format.md     # UI Intent schema format and usage
        ├── 003-tdr-format.md           # TDR format and usage (preferred over TS4)
        └── 005-knowledge-packages.md   # Knowledge packages: cliplin knowledge command
```

## Index into context store

```bash
cliplin reindex --directory .cliplin/knowledge/cliplin-framework
```

Collection: `business-and-architecture`
