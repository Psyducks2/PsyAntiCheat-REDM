# Guia Anti-Falso-Positivo

O objetivo nº1 deste projeto: **não punir jogador legítimo.** Siga este fluxo.

## 1. Comece em observação
`Config.General.observationMode = true`. Todos os detectores registram em
`anticheat_penalties` e disparam webhook `[OBSERVAÇÃO]`, mas **ninguém é punido**.

## 2. Mantenha detectores arriscados desligados
Speed, ResourceInject, Keys, FX, Resource-stop vêm `active = false`. Só ligue um
de cada vez, em observação. Veja a coluna "Risco FP" em [DETECTORS.md](DETECTORS.md).

## 3. Leia os dados antes de punir
```sql
SELECT violation_type, COUNT(*) AS n
FROM anticheat_penalties
WHERE timestamp >= NOW() - INTERVAL 2 DAY
GROUP BY violation_type ORDER BY n DESC;
```
`violation_type` com volume alto e jogadores variados = provável falso positivo.
Ajuste o threshold correspondente (ex.: `Config.Teleport.maxDistancePerTick`).

## 4. Use as whitelists
- **Staff/roles:** `Config.Anticheat.whitelistAdmins` / `whitelistRoles`.
- **Recursos:** `Config.Compat` (auto) + `Config.KickOnResourceStop.whitelist`.

## 5. Limpe falsos positivos históricos
Use `CLEANUP_FALSOS_POSITIVOS.sql` como base (ajuste os `violation_type`).

## 6. Só então desligue a observação
`observationMode = false` quando os números estiverem estáveis. Reporte FPs
persistentes via template de issue **"Falso Positivo"**.
