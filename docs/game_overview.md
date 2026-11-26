# 遊戲概要

## 一句話

迷宮塔防：蓋塔改變怪物路線，並利用不同砲塔與牆的互動守住多個基地。

## 核心循環

看怪物路線 → 擺牆和塔改道 → 用不同砲塔處理牆與怪 → 守住基地、迎接下一波。

## 操作

| 按鍵 | 做什麼 |
| --- | --- |
| 滑鼠左鍵 | 選擇並蓋牆或塔 |
| 滑鼠右鍵 | 拆除已蓋的牆或塔 |
| 數字鍵 1～9 | 選擇要蓋的東西 |
| WASD／方向鍵 | 移動鏡頭 |

## 勝利／失敗條件

- 贏：撐過全部 6 波怪物。
- 輸：所有基地都被打爆。

## 特別變化

- 牆和塔都會影響怪物路線。
- 一般砲彈遇牆會被擋住；彈跳砲塔的砲彈遇牆反彈一次。
- 破牆砲塔可以打壞牆，怪物會重新找路。怪物本身打不破牆。
- 先不做修牆、加固牆或其他牆面效果；後段波次加強，整體偏難。

## 用到的積木和範例

從 `examples/tower_defense/` 改。沿用塔防地圖編輯器、`PathGrid`、`Spawner`、`PathFollower`、基地和現有波次系統；砲彈與牆的互動另做，細節見 [architecture.md](architecture.md)。

## 分工表

主要場景負責人：1——負責遊戲設定與主場景組裝。

| 功能 | 負責人 | 負責的資料夾或檔案 |
| --- | --- | --- |
| 地圖、關卡、主場景組裝 | 1 | `examples/tower_defense/maps/`、`examples/tower_defense/levels/`、`game_config.tres`、需要時的 `project.godot` |
| 怪物、波次與難度 | 2 | `examples/tower_defense/waves/`、`examples/tower_defense/features/enemies/`、`examples/tower_defense/features/enemy_traits/` |
| 砲塔、砲彈與牆面互動 | 3 | `examples/tower_defense/features/tower/` |

1、2、3 是暫用代號，可換成組員名字。每人只改分工表上自己的資料夾；要改別人的檔案先和負責人確認。
