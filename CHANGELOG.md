# Changelog — Aim Assist [DG Fork]

## [1.0.0] - 2026-11-28
### Adicionado
- **Auxiliar de Mira Casual (`lua/core.lua`, `lua/fpcameraplayerbase.lua`):** Encaixa suavemente a mira no inimigo mais próximo do retículo ao mirar (ADS) nos primeiros `0.25s`, com verificação de linha de visão (`World:raycast`), exclusão de civis/reféns/jokers e alvo padrão no peito.
- **Menu em PT-BR (`lua/menumanager.lua`):** Configurável em *Opções de Mods -> Aim Assist [DG Fork]* (ativar/desativar, apenas ADS, apenas snap inicial, peito/cabeça, cone FOV e velocidade).
- **Auto-Updater SuperBLT:** Configurado em `dgmods-pd2/AimAssist`.
