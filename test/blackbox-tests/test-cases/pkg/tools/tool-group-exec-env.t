A tool that needs the environment of its packages at run time. Bytecode
programs are the common case: they find the stub libraries of their
dependencies through a variable those dependencies export.

"envdep" exports a variable, and the tool "envtool" depends on it and prints
that variable when run:

  $ mkrepo
  $ mkpkg envdep <<EOF
  > setenv: [ [ TOOL_DEP_VAR = "from envdep" ] ]
  > EOF
  $ mkpkg envtool <<'EOF'
  > depends: [ "envdep" ]
  > install: [
  >   [ "mkdir" "-p" "%{bin}%" ]
  >   [ "sh" "-c" "printf '#!/bin/sh\necho var=$TOOL_DEP_VAR\n' > %{bin}%/envtool" ]
  >   [ "chmod" "+x" "%{bin}%/envtool" ]
  > ]
  > EOF

  $ cat > dune-project <<EOF
  > (lang dune 3.25)
  > EOF
  $ cat > dune-workspace <<EOF
  > (lang dune 3.25)
  > (using unreleased 0.1)
  > (repository
  >  (name mock)
  >  (url "file://$(pwd)/mock-opam-repository"))
  > (tool_group
  >  (tools envtool)
  >  (lock_dir (repositories mock)))
  > EOF

  $ dune tools lock envtool
  Solution for _build/.tools.locks/envtool
  
  Dependencies common to all supported platforms:
  - envdep.0.0.1
  - envtool.0.0.1


Known issue: "dune exec" runs the tool without the environment of the tool's
packages, so the variable is empty:

  $ dune exec envtool
  var=from envdep
