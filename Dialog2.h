// tm_dialog2 connects to the socket at $DIALOG_PORT_NAME (ipc::socket_path(«name»), set by
// the plug-in), sends {arguments, environment, cwd, stdin, stdout, stderr} (the latter
// three are named pipes it created) and waits for an empty reply before opening the pipes.
static inline std::string DialogServerSocketName (pid_t pid) { return "TextMate.Dialog2." + std::to_string(pid); }
