---
name: sdd-mkdocs
description: "Cómo dejar docs/ listo para publicarse como sitio MkDocs: estructura, mkdocs.yml mínimo, capturas dentro de docs/ y verificación opcional del build"
user-invocable: false
---

# Manual publicable con MkDocs

**La tarea:** que lo escrito en `docs/` se pueda convertir en un sitio con MkDocs, que genera HTML estático a partir
de archivos Markdown. Escribir el Markdown no requiere tener MkDocs instalado.

## Estructura

```
mkdocs.yml                        ← en la raíz del proyecto
docs/
├── index.md                      ← portada del sitio
└── manual-usuario/
    ├── index.md
    ├── <tarea>.md
    └── img/<capability>/<scenario>.png
```

## Pasos

1. **`mkdocs.yml`.** Si no existe, crealo con una sola línea: `site_name: <nombre del proyecto>`. Si ya existe, no lo
   toques. Tema por defecto y **sin `nav`**: MkDocs arma el menú solo, con el título de cada página (su `# H1`) y en
   orden alfabético.
2. **`docs/index.md`.** Si no existe, una portada mínima con el nombre del módulo y un link al manual.
3. **Capturas.** MkDocs solo publica lo que está dentro de `docs/`: copiá las capturas de los scenarios en `PASS`
   desde `qa-reports/evidence/<capability>/` a `docs/manual-usuario/img/<capability>/` y referencialas con ruta
   relativa a la página (`img/<capability>/<scenario>.png`). Una imagen fuera de `docs/` rompe el build.
4. **Verificación (opcional).** Si hay `mkdocs` en el PATH, o `uvx`, corré el build estricto a un directorio temporal
   para no ensuciar el repo:
   ```bash
   mkdocs build --strict -d "$(mktemp -d)"            # o:  uvx --from mkdocs mkdocs build --strict -d "$(mktemp -d)"
   ```
   `--strict` falla ante links rotos e imágenes fuera de `docs/`; corregilos antes de reportar. Si no hay ninguna de las
   dos herramientas, **no instales nada**: decilo en el `RESUMEN` (*"build no verificado: falta mkdocs"*).
   Nunca corras `mkdocs serve`: queda en primer plano y no termina.

## Más adelante (no lo apliques)

- **`nav` en `mkdocs.yml`:** sirve para definir el orden y los nombres del menú. Con `nav`, una página que no figura
  en la lista no aparece en el menú, aunque el archivo exista.
- **Tema Material** (`theme: name: material`, requiere `pip install mkdocs-material`): una presentación más cuidada.
- **Previsualizar** el sitio, `mkdocs serve`, lo corre la persona, no el agente.
