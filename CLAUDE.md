# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repository is

A team **software architecture documentation** project for the course NSWI130 (Software System Architectures). There is no application code, lint or tests: the deliverables are Markdown documents and C4 diagrams describing *CyDormSystem (CDS)*, a dormitory management web app. Work here means editing docs and diagrams and keeping them consistent with each other. English is the working language.

The numbered top-level folders are the course milestones, in order: `01-requirements` → `02-decomposition` → `03-c4-model` → `04-qualities-and-decisions` (ADRs) → `05-peer-review` (still empty). `README.md` is the index and links every deliverable: when you add, rename or move a file, update both the tree and the link list in `README.md`.

## Build

All diagrams and `02-decomposition/architecture-decomposition.pdf` are compiled from TikZ sources (`<name>.tex` next to the output). Needs `pdflatex` and `pdftoppm`.

```sh
make                                          # build all PNGs + the PDF
make 03-c4-model/c4-l2-container.drawio.png   # build one diagram
make clean                                    # remove build/ (LaTeX intermediates)
```

The PNG resolution per file is set in the `Makefile` (`DPI`, 72 dpi = scale 1 of the original export). When adding a diagram, add its output to the matching `PNGS_*` list. The original exports are kept as `<name>_orig.png` / `<name>_orig.pdf` as a visual reference; don't edit them.

## The architecture being documented

These facts cut across several files and must stay consistent across requirements, the draft, the diagrams and ADRs:

- **Style:** modular monolith with two backend runtime containers: the **API Application** (synchronous requests, RBAC, business rules) and the **Background Worker** (scheduled monthly invoicing, PDF generation, payment reminders). A **UI SPA** talks JSON/HTTP to the API; both backends share one relational **Database**.
- **Four business modules:** Resident Management, Facility Booking, Billing & Payments, Communication. **Auth & RBAC** and **Audit Logger** are shared cross-cutting components.
- **Module dependencies (one direction, "uses"):** Facility Booking → Billing; Billing → Resident Management; Resident Management, Facility Booking and Billing → Communication. Modules ask the owning module for results instead of duplicating its rules.
- **Four roles:** Student, Administrator, Housekeeper, Technician.
- **External systems:** Mail Provider (SMTP), Payment Provider (HTTPS + webhooks), Smart Laundry Machines (MQTT).
- **Six MVP features**, each with a feature breakdown and responsibilities in `01-requirements/features-and-responsibilities.md`: student registration, laundry booking, monthly invoices, complaints, study-room & gym booking, cleaning & maintenance requests.

`02-decomposition/architecture-draft.md` maps features to modules (§1–2) and, in §5, maps a feature's responsibilities onto C4 containers/components. Only study-room & gym booking is mapped so far; new mappings should follow that table format and name the components exactly as they appear in the C4 L3 diagrams (e.g. Booking & Facility Service, Facility & Task Repository, Notification Composer, Email Notification Service, Auth & RBAC Middleware).

## Conventions

- **Requirements format:** each feature is a `## - Features : <name>` section with a user story, a numbered **Feature breakdown**, and **Responsibilities** grouped under headings, separated by `___`.
- **Diagrams:** edit the `.tex`, not the PNG. Each diagram is a `standalone` TikZ picture whose coordinates are pixels of the original export (`x=1pt, y=-1pt`, so y grows downwards), with font sizes set by `\fs{<size>}`. The decomposition is an A4 `article` page in pixels of a 110 dpi render. Most files (the `*.drawio.tex` ones) were converted mechanically from draw.io and use absolute coordinates for every box, edge corner and label. `student-registration-dynamic-diagram.tex` and `architecture-decomposition.tex` were written by hand and use small macros (`\element`, `\boundarybox`, `\group`, `\resp`). The `.drawio` part of some file names is historical: it keeps the README links valid. Dynamic diagrams go in `03-c4-model/dynamic-diagram/`.
- **Mermaid** is used for inline diagrams in Markdown (module dependencies, application structure).
- **ADRs** live in `04-qualities-and-decisions/adr/`, use the template in its `README.md` (Status / Date / Context / Decision / Consequences), and must be added to the index table there. Planned ADRs: 001 modular monolith + background worker, 002 shared relational DB with logical module schemas, 003 asynchronous MQTT & payment webhook integrations.
- `cours/` (local course materials) and `build/` are git-ignored; don't commit them.
