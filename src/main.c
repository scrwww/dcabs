#include "raylib.h"
#include <sys/types.h>

int main(void)
{
    const int screenWidth = 400;
    const int screenHeight = 900;

    InitWindow(screenWidth, screenHeight, "raylib [models] example - rotating cube");

    Camera camera = { 0 };
    camera.position = (Vector3){ 0.0f, 3.0f, 3.0f };
    camera.target = (Vector3){ 0.0f, 0.0f, 0.0f };
    camera.up = (Vector3){ 0.0f, 1.0f, 0.0f };
    camera.fovy = 45.0f;
    camera.projection = CAMERA_PERSPECTIVE;

    Model model = LoadModelFromMesh(GenMeshCube(1.0f, 1.0f, 1.0f));
    
    Image img = LoadImage("dirt.png");
    
    if (img.data == NULL) {
        img = LoadImage("assets/dirt.png");
    }
    
    Texture2D texture;

    if (img.data == NULL) {
        Image fallback = GenImageChecked(256, 256, 32, 32, RED, BLACK);
        texture = LoadTextureFromImage(fallback);
        UnloadImage(fallback);
    } else {
        texture = LoadTextureFromImage(img);
        UnloadImage(img);
    }

    model.materials[0].maps[MATERIAL_MAP_DIFFUSE].texture = texture;

    float rotation = 0.0f;

    SetTargetFPS(60);
    while (!WindowShouldClose())  
    {
        rotation += 1.0f;
        BeginDrawing();

            ClearBackground(RAYWHITE);

            BeginMode3D(camera);

                DrawModelEx(model, (Vector3){ 0.0f, 0.0f, 0.0f }, (Vector3){ 0.5f, 1.0f, 0.0f },
                    rotation, (Vector3){ 1.0f, 1.0f, 1.0f }, WHITE);

                DrawGrid(10, 1.0f);

            EndMode3D();

            DrawFPS(10, 10);

        EndDrawing();
    }

    UnloadTexture(texture);
    UnloadModel(model);

    CloseWindow();    
    return 0;
}
