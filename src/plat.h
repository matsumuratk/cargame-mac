#pragma once
// platform differences: resource / user folders, framebuffer size, mouse and full screen
#include <string>
#include "raylib.h"
void platInit();                    // sets gRoot and gUser
void fbSize(int&w,int&h);           // window framebuffer in physical pixels
Vector2 mousePx();                  // mouse position in framebuffer pixels
bool isFull(); void toggleFull();
bool modeKey();                     // window / full screen shortcut pressed this frame
#ifdef __APPLE__
#define KEY_MODE_LABEL "Cmd+F"
#else
#define KEY_MODE_LABEL "F11"
#endif
