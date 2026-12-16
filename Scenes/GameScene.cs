using System.Numerics;
using ImGuiNET;
using Raylib_cs;
using Wriggle.Core;

namespace My2DGame.Scenes;

// Your first scene. New to this? https://github.com/Ibi-bit/Wriggle/wiki
public sealed class GameScene : Scene
{
    public override string Name => "Game";

    // Things to remember between frames: positions, health, score...
    private Vector2 _playerPosition;
    private float _playerSpeed = 300f;
    private float _playerSize = 48f;
    private Color _playerColor = Color.SkyBlue;
    private Camera2D _camera;

    // Set up: runs once when the scene opens. Load assets, bind keys.
    public override void OnEnter()
    {
        _playerPosition = Vector2.Zero;
        _camera = new Camera2D { Zoom = 1f };

        Controller.Rebind("move-x",
            InputBinding.KeyboardAxis(KeyboardKey.A, KeyboardKey.D),
            InputBinding.KeyboardAxis(KeyboardKey.Left, KeyboardKey.Right));
        Controller.Rebind("move-y",
            InputBinding.KeyboardAxis(KeyboardKey.W, KeyboardKey.S),
            InputBinding.KeyboardAxis(KeyboardKey.Up, KeyboardKey.Down));
        Controller.Rebind("change-color", InputBinding.Keyboard(KeyboardKey.Space));
    }

    // Game logic: runs every frame. dt is the seconds since the last frame.
    public override void Update(float dt)
    {
        Vector2 direction = new(Controller.Value("move-x"), Controller.Value("move-y"));
        if (direction.LengthSquared() > 1f) direction = Vector2.Normalize(direction);

        _playerPosition += direction * _playerSpeed * dt;

        if (Controller.WasPressed("change-color"))
            _playerColor = new Color(Random.Shared.Next(256), Random.Shared.Next(256), Random.Shared.Next(256), 255);

        _camera.Offset = new Vector2(Raylib.GetScreenWidth(), Raylib.GetScreenHeight()) / 2f;
    }

    // Drawing: runs every frame, after Update.
    public override void Draw()
    {
        // World: moves with the camera.
        Raylib.BeginMode2D(_camera);
        Vector2 size = new(_playerSize);
        Raylib.DrawRectangleV(_playerPosition - size / 2f, size, _playerColor);
        Raylib.EndMode2D();

        // HUD: fixed to the screen.
        const string help = "WASD / arrows to move, Space to change colour";
        int x = (Raylib.GetScreenWidth() - Raylib.MeasureText(help, 20)) / 2;
        Raylib.DrawText(help, x, Raylib.GetScreenHeight() - 50, 20, Color.LightGray);
    }

    // Dev tools: ImGui sliders and buttons for tweaking while the game runs.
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

    // Clean up: runs once when you leave the scene. Unload what OnEnter loaded.
    public override void OnExit()
    {
    }
}
