# Open-source dependency and reuse register

License review is performed per component; a repository's license does not automatically cover its dependencies, logos, trademarks, hosted services or documentation.

| Project/component | Intended use | License observed | Decision |
|---|---|---|---|
| ERPNext (frappe/erpnext) | Study accounting domain concepts and workflows; no source copied | GPL-3.0 | Do not merge its code into this MIT-licensed project without a separate GPL compatibility and distribution review |
| FastAPI | API framework | MIT | Compatible |
| Pydantic | Request/response validation | MIT | Compatible |
| Uvicorn | ASGI server | BSD-3-Clause | Compatible |
| React | Web UI | MIT | Compatible |
| Vite | Web build tooling | MIT | Compatible |
| Flutter | Android and desktop client | BSD-3-Clause | Compatible |

## License policy

- The root MIT LICENSE applies only to original code in this repository.
- Third-party components retain their own licenses and notices.
- Do not copy ERPNext source files, branding, screenshots or documentation into this repository as part of the initial integration.
- Re-check exact package versions and transitive dependency licenses before each release; the table is a preliminary project-level review, not legal advice.
- Keep a generated SBOM and third-party notices as release engineering matures.
