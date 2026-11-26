# 遊戲架構

## 最小可玩的版本

一個出怪口、一個基地、一座基本塔和一波怪；玩家能蓋牆改路，怪物能到基地或被塔打倒。

## 場景和負責人

| 路徑 | 做什麼 | 負責人 |
| --- | --- | --- |
| `examples/tower_defense/levels/`、`maps/` | 最小關卡、正式迷宮與多個基地 | 1 |
| `game_config.tres`、需要時的 `project.godot` | 遊戲入口與關卡設定 | 1 |
| `examples/tower_defense/waves/`、`features/enemies/`、`features/enemy_traits/` | 六波偏難的怪物安排 | 2 |
| `examples/tower_defense/features/tower/` | 砲彈、特殊砲塔、只會被砲塔打壞的牆 | 3 |
| `examples/tower_defense/features/builder/`、`addons/ngdc_pathfinding/` | 沿用現有蓋造物與尋路功能，不修改 | — |

## 怎麼接

- 沿用 `Builder` 的 `tower_scenes` 與 `wall_scene`；1 在關卡場景設定中加入新砲塔和新牆，不改 `Builder` 腳本。
- `Tower` 保留選目標和攻擊間隔，改為發射 `TowerProjectile`。彈體場景放在 `features/tower/projectile.tscn`，由 `features/tower/scripts/tower_projectile.gd` 控制。
- `TowerProjectile.setup(target: Node2D, damage: float, wall_response: int, wall_damage: float) -> void` 設定目標和攻擊。`wall_response` 使用 `BLOCK`、`BOUNCE_ONCE`、`DAMAGE_WALL` 三種反應；每顆彈最多反彈一次。
- 彈體沿飛行路線檢查 `buildings` 群組中的 `TDWall`。一般塔使用 `BLOCK`，彈跳塔使用 `BOUNCE_ONCE`；命中怪時彈體先呼叫 `enemy.damage(damage)`，再發出 `enemy_hit(enemy: Node2D, damage: float)`。`Tower` 接到後發出原本的 `Tower.hit`，讓現有 `TowerTrait.on_hit()` 掛件繼續生效。
- 新牆 `TowerBreakableWall` 繼承 `TDWall`，提供 `damage_from_tower(amount: float) -> void`。它對怪物仍是不可破壞的牆（`breakable = false`），但砲彈可以另外扣它的耐久；耐久歸零時發出繼承的 `broken` 訊號，交給現有 `Builder` 移除障礙、讓 `PathGrid` 更新路線。
- 多個基地使用現成 `BaseGroup` 的「各自的血：全部被打爆才輸」規則；怪物走不到被打爆的基地時由現成的 `Spawner` 重新指定目標。

## 自己做什麼、沿用什麼

現有 `Tower` 會直接扣怪物血，畫面只畫短暫的射擊線；`TowerTrait` 只能在命中怪物後生效，無法處理飛行中的砲彈撞牆。因此在 `features/tower/` 新增砲彈和特殊塔，不把牆面碰撞塞進掛件，也不改 `core/`、`addons/` 或 `Builder`。沿用 `TDWall.broken`、`Builder` 的障礙物登記和 `PathGrid` 的即時重算。

## 今晚先不做

不做修牆、加固牆、反向效果、多次彈跳或複雜爆炸；牆只會擋住一般砲彈、讓彈跳砲彈反彈一次，或被破牆砲塔打壞。
