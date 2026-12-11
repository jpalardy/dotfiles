complete -c roc -f

complete -c roc -n "__fish_use_subcommand" -a "build" -d "Build a Roc app"
complete -c roc -n "__fish_use_subcommand" -a "check" -d "Check the code for problems, without building"
complete -c roc -n "__fish_use_subcommand" -a "docs" -d "Generate documentation for a Roc package"
complete -c roc -n "__fish_use_subcommand" -a "help" -d "Print help message"
complete -c roc -n "__fish_use_subcommand" -a "repl" -d "Launch the interactive Roc REPL"
complete -c roc -n "__fish_use_subcommand" -a "run" -d "Run a Roc app"
complete -c roc -n "__fish_use_subcommand" -a "test" -d "Run all `expect` tests"
complete -c roc -n "__fish_use_subcommand" -a "version" -d "Print the Roc version"

complete -c roc -F -a "(__fish_complete_suffix .roc)"

