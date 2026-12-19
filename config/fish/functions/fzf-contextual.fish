function __fzf_contextual
  # nodejs
  if [ -e "package.json" ]
    echo "npm outdated"
    echo "ncu -u"
    echo "npm install"
    echo "npm audit fix"
    echo "rm -rf package-lock.json node_modules; npm install"
  end

  if test -e package.json; and grep -q '"typescript"' package.json
    echo "npm install -g typescript-language-server typescript@6"
  end

  # elm
  if [ -e "elm.json" ]
    echo "npm install -g @elm-tooling/elm-language-server elm-json elm-format"
    echo "elm-json upgrade"
  end

  # go
  if [ -e "go.mod" ]
    echo "go get -u"
    echo "go mod tidy"
    echo "go install golang.org/x/tools/gopls@latest"
  end

  # zig
  if [ -e "main.zig" ]
    echo "zig run main.zig"
    echo "ls *.zig | entr -c -s 'ding zig run main.zig'"
    echo "ls *.zig | entr -c -s 'ding zig test main.zig'"
  end

  # elixir
  if [ -e "mix.exs" ]
    echo "mix deps.get"
    echo "mix deps.compile"
    echo "mix format --migrate"
    echo "mix hex.outdated"
    echo "mix deps.update --all; and mix deps.unlock --unused"
    echo ""
    test -d .elixir_ls; and echo "rm -rf -v .elixir_ls"
    test -d _build;     and echo "rm -rf -v _build"
    test -d deps;       and echo "rm -rf -v deps"
  end
end

function fzf-contextual
  __fzf_contextual | fzf --multi --exit-0 | while read -l r; set result $result $r; end
  and commandline -- $result

  commandline -f repaint
end
