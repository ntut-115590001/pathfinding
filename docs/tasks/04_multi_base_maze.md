# 04 畫正式迷宮與多個基地

- 狀態：還沒做
- 誰：1
- 用：編輯器
- 先要有：01
- 做完會看到：一張正式迷宮地圖有多個出怪口和基地；所有基地都被打爆才算輸。
- 照：`examples/tower_defense/README.md` 的「地圖頁」和「好幾個出怪口、好幾個基地」
- 放：`examples/tower_defense/maps/tower_maze.tres`、`examples/tower_defense/levels/tower_maze.tscn`、需要時更新 `game_config.tres`
- 可以動的檔案：上述地圖、關卡和遊戲設定檔
- 不要：改 `features/`、`waves/`、`core/` 或其他人的資料夾
- 怎樣算完成：用編輯器試玩時，每個出怪口都能走到基地；怪物會繞過塔和不能破壞的牆；所有基地都被打爆才出現失敗畫面。
- 備註：地圖和關卡從頭到尾由 1 負責。
