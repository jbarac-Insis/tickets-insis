# Devolver hallazgos al desarrollo

Los reportes de `qa` (`verification-report.md`), `review` (`review-report.md`) y `e2e` (`qa-reports/e2e-<capability>.md`)
pueden traer hallazgos: tests o scenarios en `FAIL`, un `MUST FIX`, bugs. Si la persona quiere corregirlos, **vuelven al
desarrollo** y el ciclo revalida lo que se vio afectado. Esto aplica a los pasos que tienen `findings_to` en
`workflow.json`; el resto del ciclo sigue igual.

> **Cómo funciona.** El flujo no tiene ciclos: devolver es **volver a correr un paso anterior** (`backend` o `frontend`).
> Cuando el gate lo lanza de nuevo, todo lo que depende de él queda **🔄 desactualizado**: lo que se validó ya no
> corresponde al código actual. `approve.sh final` rechaza el cierre y `archive-gate.sh` bloquea el archivado mientras
> quede algo desactualizado.

## Pasos

1. **Qué se corrige.** Resumí los hallazgos del reporte (id, severidad, área) y preguntá (`AskUserQuestion`) cuáles se
   devuelven. Por defecto, los bloqueantes: `FAIL`, `MUST FIX`, severidad `CRÍTICO` o `MAYOR`.
2. **A quién.** Cada hallazgo trae su **área** (`backend` o `frontend`). Si es `a determinar`, o si el paso al que
   correspondería está salteado, preguntale a la persona. Solo se puede devolver a los pasos que lista `findings_to`.
3. **Registrá la devolución** (una por cada destino):
   `bash .claude/skills/sdd-workflow/hooks/return.sh <paso-origen> <paso-destino> "<motivo>"`. Si lo rechaza, leé por qué.
4. **Delegá** al agente de desarrollo con la plantilla `delegation-template.md`, variante *devolución de hallazgos*:
   `Paso: <backend|frontend>`, el reporte y los ids a corregir, y las palabras de la persona. Si hay hallazgos de las dos
   áreas, podés lanzar los dos juntos; cada uno se aprueba por separado.
5. **Verificá y pedí la aprobación** del paso de desarrollo como siempre (`ESTADO`, tests, cobertura).
6. **Revalidá, en orden.** Al aprobar el desarrollo, `status.sh` muestra 🔄 en los pasos que dependen de él y como
   "Siguiente paso" el primero. Para cada uno, la persona elige:
   - **Volver a correrlo.** `qa` y `review` conviene repetirlos siempre. `e2e`: solo los scenarios que fallaron
     (`Alcance: solo «<scenario>»`); el reporte actualiza esas filas y conserva las demás. `docs`: solo si cambió algo
     visible para la persona usuaria.
   - **Aprobarlo igual** (`approve.sh <paso>`), si no hace falta repetirlo. Queda registrado en el log como una decisión
     de la persona.
7. **Límite.** Máximo **3 devoluciones** por ciclo (`return.sh` cuenta las del log). Después preguntá si seguir o detener:
   probablemente el problema esté en la spec o en el diseño, no en el código.

## Qué no hacer

- No arregles vos el código: lo corrige el agente de desarrollo.
- No cambies la spec para que un hallazgo "pase": si el hallazgo muestra que la spec está mal, es un cambio de spec
  (se vuelve a `specs`, y todo lo posterior se revalida).
- No apruebes por la persona: las aprobaciones de la revalidación también son suyas.
