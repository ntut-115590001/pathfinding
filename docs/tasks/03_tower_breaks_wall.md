# 03 讓砲塔打壞牆

- 狀態：還沒做
- 誰：3＋1
- 用：一起
- 先要有：02
- 做完會看到：破牆砲塔能打壞牆；怪物本身打不破牆，牆消失後怪物會重新尋路。
- 照：`examples/tower_defense/features/builder/scripts/block.gd`、`examples/tower_defense/features/builder/scripts/builder.gd`、`docs/architecture.md`
- 放：砲塔和新牆放在 `examples/tower_defense/features/tower/`；1 在 `examples/tower_defense/levels/` 的關卡設定中選用新牆與破牆砲塔
- 可以動的檔案：3 只改 `examples/tower_defense/features/tower/`；1 只改 `examples/tower_defense/levels/`
- 不要：改 `features/builder/`、`addons/`、其他人的資料夾或根目錄主場景
- 怎樣算完成：在自己的測試場景按 F6，破牆砲塔能打掉牆；怪物不會攻擊或打掉牆，牆消失後尋路會更新。關卡中能選到破牆砲塔和新牆。
- 備註：新牆仍設定為怪物不可破壞；由砲塔專用的耐久與 `broken` 訊號處理破牆。
