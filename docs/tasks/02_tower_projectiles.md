# 02 加入砲彈擋牆與反彈

- 狀態：還沒做
- 誰：3
- 用：AI
- 先要有：無
- 做完會看到：基本砲塔的砲彈撞牆會消失；彈跳砲塔的砲彈撞牆會反彈一次，再打中怪時扣血。
- 照：`examples/tower_defense/features/tower/scripts/tower.gd`、`examples/tower_defense/features/tower_traits/scripts/tower_trait.gd`、`docs/architecture.md`
- 放：`examples/tower_defense/features/tower/`
- 可以動的檔案：只有 `examples/tower_defense/features/tower/`
- 不要：改 `Builder`、`TDWall`、`PathGrid`、`core/`、`addons/` 或別人的資料夾
- 怎樣算完成：新增 `test.tscn` 按 F6 可直接測；一般砲彈會被牆擋下，彈跳砲彈最多反彈一次，砲彈打中怪會扣血，現有緩速／範圍掛件仍能在命中時生效。
- 備註：這張卡不等最小關卡完成；用自己的測試場景，只改分工表上自己的 `features/tower/` 資料夾。
