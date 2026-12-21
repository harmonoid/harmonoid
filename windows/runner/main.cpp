#include <Windows.h>
#include <shobjidl.h>
#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>

#include "utils.h"
#include "flutter_window.h"
#include "window_plus/window_plus_plugin_c_api.h"

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t* command_line, _In_ int show_command) {
  WindowPlusPluginCApiHandleSingleInstance(kWindowClassName, NULL);
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);
  // Before any window, or the taskbar groups it apart from the shortcuts.
  ::SetCurrentProcessExplicitAppUserModelID(kAppUserModelId);
  flutter::DartProject project(L"data");
  std::vector<std::string> command_line_arguments = GetCommandLineArguments();
  project.set_ui_thread_policy(flutter::UIThreadPolicy::RunOnSeparateThread);
  // Impeller has slower rasterization & higher memory usage than Skia on Windows.
  project.set_impeller_switch(flutter::ImpellerSwitch::Disabled);
  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));
  FlutterWindow window(project);
  Win32Window::Point origin(10, 10);
  Win32Window::Size size(1280, 720);
  if (!window.CreateAndShow(L"Harmonoid", origin, size)) {
    return EXIT_FAILURE;
  }
  window.SetQuitOnClose(true);
  MSG msg;
  while (GetMessage(&msg, nullptr, 0, 0)) {
    TranslateMessage(&msg);
    DispatchMessage(&msg);
  }
  ::CoUninitialize();
  return EXIT_SUCCESS;
}
