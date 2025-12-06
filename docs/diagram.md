repo-gitops/
│
├── clusters/                              ◄── Per-environment declarations
│   │
│   ├── dev/
│   │   │
│   │   ├── apps/                          ◄── Application deployments per environment
│   │   │   ├── monaco/appset.yaml
│   │   │   ├── maranello/appset.yaml
│   │   │   └── bilbao/appset.yaml
│   │   │
│   │   ├── addons/                        ◄── Infrastructure addons for this environment
│   │   │   ├── longhorn/appset.yaml
│   │   │   └── goldilocks/appset.yaml
│   │   │
│   │   ├── root-applications.yaml         ◄── Master ApplicationSet (apps)
│   │   └── root-addons.yaml               ◄── Master ApplicationSet (addons)
│   │
│   ├── qa/
│   │   ├── apps/
│   │   │   ├── monaco/appset.yaml
│   │   │   ├── maranello/appset.yaml
│   │   │   └── bilbao/appset.yaml
│   │   ├── addons/
│   │   │   ├── longhorn/appset.yaml
│   │   │   ├── goldilocks/appset.yaml
│   │   │   └── metrics-server/appset.yaml
│   │   ├── root-applications.yaml
│   │   └── root-addons.yaml
│   │
│   ├── staging/
│   │   ├── apps/
│   │   ├── addons/
│   │   ├── root-applications.yaml
│   │   └── root-addons.yaml
│   │
│   └── prod/
│       ├── apps/
│       ├── addons/
│       ├── root-applications.yaml
│       └── root-addons.yaml
│
├── templates/                             ◄── Reusable templates
│   ├── app-template.yaml                  ◄── Base Application template (reference only)
│   └── helm-defaults.yaml                 ◄── Common values shared by all charts
│
└── apps/                                  ◄── Application configurations (referenced by multi-source)
    ├── monaco/
    │   └── helm/
    │       └── values.yaml                ◄── Monaco-specific configuration
    │
    ├── maranello/
    │   └── helm/
    │       └── values.yaml                ◄── Maranello-specific configuration
    │
    └── bilbao/
        └── helm/
            └── values.yaml                ◄── Bilbao-specific configuration