#include "common.h"
#include "plat.h"
#include <cstdlib>
#include <sys/stat.h>
extern "C" { struct GLFWwindow; GLFWwindow* glfwGetCurrentContext(void); void glfwGetFramebufferSize(GLFWwindow*,int*,int*); void glfwGetWindowSize(GLFWwindow*,int*,int*); void glfwGetCursorPos(GLFWwindow*,double*,double*); }
std::string gUser;
void platInit(){
  gRoot=GetApplicationDirectory();gUser=gRoot;
#ifdef __APPLE__
  std::string res=gRoot+"../Resources/";if(DirectoryExists((res+"data").c_str()))gRoot=res; // inside RAINRUNNER.app
  if(const char*h=getenv("HOME")){std::string b=std::string(h)+"/Library/Application Support";mkdir(b.c_str(),0755);b+="/RAINRUNNER";mkdir(b.c_str(),0755);if(DirectoryExists(b.c_str()))gUser=b+"/";}
#endif
}
void fbSize(int&w,int&h){glfwGetFramebufferSize(glfwGetCurrentContext(),&w,&h);}
Vector2 mousePx(){GLFWwindow*g=glfwGetCurrentContext();int w,h,fw,fh;double x,y;glfwGetWindowSize(g,&w,&h);glfwGetFramebufferSize(g,&fw,&fh);glfwGetCursorPos(g,&x,&y);return {(float)(x*fw/std::max(w,1)),(float)(y*fh/std::max(h,1))};}
#ifdef __APPLE__
// a real full-screen window: a borderless one stays below the menu bar and the Dock
bool isFull(){return IsWindowFullscreen();} void toggleFull(){ToggleFullscreen();}
bool modeKey(){bool cmd=IsKeyDown(KEY_LEFT_SUPER)||IsKeyDown(KEY_RIGHT_SUPER);return IsKeyPressed(KEY_F11)||(cmd&&IsKeyPressed(KEY_F))||(IsKeyDown(KEY_LEFT_ALT)&&IsKeyPressed(KEY_ENTER));}
#else
bool isFull(){return IsWindowState(FLAG_BORDERLESS_WINDOWED_MODE);} void toggleFull(){ToggleBorderlessWindowed();}
bool modeKey(){return IsKeyPressed(KEY_F11)||(IsKeyDown(KEY_LEFT_ALT)&&IsKeyPressed(KEY_ENTER));}
#endif
