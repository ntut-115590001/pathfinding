# 01 做出最小可玩關卡

- 狀態：還沒做
- 誰：1
- 用：編輯器
- 先要有：無
- 做完會看到：一個出怪口、一個基地、一座基本塔和一波怪；怪會沿著牆繞路，玩家可以守住或輸掉。
- 照：`examples/tower_defense/README.md` 的「塔防編輯器」和 `docs/architecture.md`
- 放：`examples/tower_defense/maps/first_playable.tres`、`examples/tower_defense/levels/first_playable.tscn`；需要時更新 `game_config.tres`
- 可以動的檔案：上述地圖、關卡和遊戲設定檔
- 不要：改 `core/`、`addons/`、`Builder` 腳本或其他人的資料夾
- 怎樣算完成：在 Godot 開啟 `examples/tower_defense/map_editor/map_editor.tscn` 按 F6，能存出關卡並玩完一波；牆能讓怪繞路。
- 備註：波次先沿用現有的 `waves/default.tres`，不要等正式波次完成。
