using System.Numerics;
using ImGuiNET;
using Raylib_cs;
using Wriggle.Core;

namespace My2DGame.Scenes;

// ============================================================================
//  YOUR FIRST SCENE
// ============================================================================
//
//  A scene is one screen of your game: a menu, a level, a game over screen.
//  Wriggle calls the methods below for you, in this order:
//
//      OnEnter()              once, when the scene opens
//        |
//        +--> Update(dt)      every frame: change things
//        |    Draw()          every frame: show things
//        |    DrawDebugUI()   every frame: dev tools
//        +--- (repeat)
//        |
//      OnExit()               once, when you leave the scene
//
//  Run it, move the square with WASD or the arrow keys, then start changing
//  numbers and see what happens. Delete anything you don't need.
// ============================================================================

public sealed class GameScene : Scene
{
    // Shown in the debug window.
    public override string Name => "Game";

    // ------------------------------------------------------------------------
    //  VARIABLES
    //  Anything that has to be remembered from one frame to the next goes
    //  here: positions, health, score, timers, lists of enemies, textures.
    //  (A variable declared inside Update is recreated every single frame.)
    // ------------------------------------------------------------------------

    private Vector2 _playerPosition;
    private float _playerSpeed = 300f; // pixels per second
    private float _playerSize = 48f;
    private Color _playerColor = Color.SkyBlue;

    private Camera2D _camera;

    // private Texture2D _playerTexture;

    // ------------------------------------------------------------------------
    //  SET UP
    //  Runs once each time the scene opens. This is the place to:
    //    - give variables their starting values
    //    - load textures, sounds, fonts and levels
    //    - decide which keys do what
    //  Never load files in Update or Draw, or you'll load them 60 times a second.
    // ------------------------------------------------------------------------

    public override void OnEnter()
    {
        _playerPosition = Vector2.Zero;

        // zoom 1 = normal size. A camera left at zoom 0 draws nothing!
        _camera = new Camera2D { Zoom = 1f };

        // Give an action a name and the keys that trigger it. The rest of your
        // code asks about "move-x", so changing the keys later is easy.
        // (Rebind replaces old keys, so it's safe when this scene reopens.)
        Controller.Rebind("move-x",
            InputBinding.KeyboardAxis(KeyboardKey.A, KeyboardKey.D),
            InputBinding.KeyboardAxis(KeyboardKey.Left, KeyboardKey.Right));
        Controller.Rebind("move-y",
            InputBinding.KeyboardAxis(KeyboardKey.W, KeyboardKey.S),
            InputBinding.KeyboardAxis(KeyboardKey.Up, KeyboardKey.Down));
        Controller.Rebind("change-color", InputBinding.Keyboard(KeyboardKey.Space));

        // Loading an image: put player.png in Content/textures/, then:
        // _playerTexture = Raylib.LoadTexture(
        //     Path.Combine(AppContext.BaseDirectory, "Content", "textures", "player.png"));
    }

    // ------------------------------------------------------------------------
    //  UPDATE
    //  Runs every frame, before drawing. All your game logic goes here:
    //  reading input, movement, physics, collisions, AI, score, win/lose.
    //  Don't draw anything here.
    //
    //  dt ("delta time") is how many seconds the last frame took. Multiply
    //  anything that happens over time by it, so your game runs at the same
    //  speed at 30 fps and at 240 fps.
    // ------------------------------------------------------------------------

    public override void Update(float dt)
    {
        // 1. Read input.
        //    Value      -> -1 to 1, for movement
        //    IsDown     -> true for as long as the key is held
        //    WasPressed -> true only on the frame the key goes down
        Vector2 direction = new(Controller.Value("move-x"), Controller.Value("move-y"));

        // Stops diagonal movement being faster than straight movement.
        if (direction.LengthSquared() > 1f) direction = Vector2.Normalize(direction);

        // 2. Change the game state.
        _playerPosition += direction * _playerSpeed * dt;

        if (Controller.WasPressed("change-color"))
            _playerColor = new Color(Random.Shared.Next(256), Random.Shared.Next(256), Random.Shared.Next(256), 255);

        // 3. React to the result: collisions, scoring, changing scene...
        //    if (_health <= 0) Scenes.ChangeTo<GameOverScene>();
        //    (A new scene has to be registered first, see Core/Game.cs.)

        // Keep (0, 0) in the middle of the window, even if it's resized.
        _camera.Offset = new Vector2(Raylib.GetScreenWidth(), Raylib.GetScreenHeight()) / 2f;
    }

    // ------------------------------------------------------------------------
    //  DRAW
    //  Runs every frame, after Update. Only put drawing code here.
    //  The screen is already cleared for you, and things drawn later appear
    //  on top of things drawn earlier.
    // ------------------------------------------------------------------------

    public override void Draw()
    {
        // THE WORLD: everything between these two lines moves with the camera.
        // Background first, then the level, then characters, then effects.
        Raylib.BeginMode2D(_camera);

        Vector2 size = new(_playerSize);
        Raylib.DrawRectangleV(_playerPosition - size / 2f, size, _playerColor);

        // With the texture loaded, draw that instead:
        // Raylib.DrawTextureV(_playerTexture, _playerPosition, Color.White);

        Raylib.EndMode2D();

        // THE HUD: after EndMode2D you're drawing in screen pixels, with (0, 0)
        // in the top left. Health bars, score and text that shouldn't move.
        const string help = "WASD / arrows to move, Space to change colour";
        int x = (Raylib.GetScreenWidth() - Raylib.MeasureText(help, 20)) / 2;
        Raylib.DrawText(help, x, Raylib.GetScreenHeight() - 50, 20, Color.LightGray);
        Raylib.DrawText("Edit Scenes/GameScene.cs to make this your game", 12, Raylib.GetScreenHeight() - 20, 10, Color.Gray);
    }

    // ------------------------------------------------------------------------
    //  DEBUG UI
    //  Sliders, buttons and readouts for you while you make the game. Great
    //  for finding a jump height that feels right without restarting.
    //  This is Dear ImGui; press F1 in game to see everything it can do.
    // ------------------------------------------------------------------------

    public override void DrawDebugUI()
    {
        ImGui.SetNextWindowPos(new Vector2(12f, 230f), ImGuiCond.FirstUseEver);
        if (ImGui.Begin("Player", ImGuiWindowFlags.AlwaysAutoResize))
        {
            ImGui.SliderFloat("Speed", ref _playerSpeed, 0f, 1000f);
            ImGui.SliderFloat("Size", ref _playerSize, 8f, 256f);
            ImGui.Text($"Position: {_playerPosition}");
            if (ImGui.Button("Back to the middle")) _playerPosition = Vector2.Zero;
        }
        ImGui.End();
    }

    // ------------------------------------------------------------------------
    //  CLEAN UP
    //  Runs once when you switch away from this scene. If you loaded it in
    //  OnEnter, unload it here.
    // ------------------------------------------------------------------------

    public override void OnExit()
    {
        // Raylib.UnloadTexture(_playerTexture);
    }

    // ------------------------------------------------------------------------
    //  YOUR OWN METHODS
    //  When Update or Draw gets long, move chunks into methods down here, like
    //  SpawnEnemy() or DrawHealthBar(). When something gets big enough to have
    //  its own variables (a Player, an Enemy), give it its own class and file.
    // ------------------------------------------------------------------------
}
