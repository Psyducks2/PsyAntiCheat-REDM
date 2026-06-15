# Política de Segurança

## Reportar vulnerabilidades

Não abra issue pública para vulnerabilidades. Envie um report privado via
**GitHub Security Advisories** (aba *Security* → *Report a vulnerability*) ou
pelo Discord da comunidade (canal de contato no README).

## Credenciais

Este resource **nunca** deve conter tokens, guild IDs ou webhooks reais no
código versionado. Preencha-os apenas no seu `config.lua` local (já protegido
contra commit acidental — veja `.gitignore` para padrões locais).

Se você acredita que um token foi exposto em um commit:
1. **Rotacione imediatamente** o token no Discord Developer Portal.
2. Gere um novo webhook e descarte o antigo.
3. Reporte conforme acima.

## Versões suportadas

Apenas a última `MINOR` da última `MAJOR` recebe correções de segurança.
