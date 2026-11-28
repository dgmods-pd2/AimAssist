# Changelog — Aim Assist [DG Fork]

## [1.0.1] - 2026-11-28
### Corrigido
- **Origem da câmera e rotação no mesmo frame (`lua/core.lua`):**
  - Corrigido `cam_pos` para usar `player:camera():position()` (altura dos olhos) em vez de `_parent_unit:position()` (altura dos pés, que fazia o `World:raycast` bater no chão e bloquear o snap).
  - Atualizado `cam_base._output_data.rotation` e `cam:set_rotation(new_rot)` junto com `spin`/`pitch` para aplicar o snap imediatamente no mesmo frame.
  - Ajustado `slot_mask` para `world_geometry`, cone padrão para `10°` e janela inicial de snap para `0.35s`.

## [1.0.0] - 2026-11-28
### Adicionado
- **Auxiliar de Mira Casual (`lua/core.lua`, `lua/fpcameraplayerbase.lua`):** Encaixa suavemente a mira no inimigo mais próximo do retículo ao mirar (ADS) nos primeiros `0.25s`, com verificação de linha de visão (`World:raycast`), exclusão de civis/reféns/jokers e alvo padrão no peito.
- **Menu em PT-BR (`lua/menumanager.lua`):** Configurável em *Opções de Mods -> Aim Assist [DG Fork]* (ativar/desativar, apenas ADS, apenas snap inicial, peito/cabeça, cone FOV e velocidade).
- **Auto-Updater SuperBLT:** Configurado em `dgmods-pd2/AimAssist`.
