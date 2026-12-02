Editing the tools of a tool group after the group was locked. The lock
directory still describes the old tools, so the group has to be locked again
before it can be used.

  $ mkrepo
  $ mktool() {
  > mkpkg $1 $2 <<EOF
  > install: [
  >   [ "mkdir" "-p" "%{bin}%" ]
  >   [ "sh" "-c" "printf '#!/bin/sh\necho $1 $2\n' > %{bin}%/$1" ]
  >   [ "chmod" "+x" "%{bin}%/$1" ]
  > ]
  > EOF
  > }
  $ mktool foo 0.0.1
  $ mktool foo 0.0.2
  $ mktool bar 0.0.1
  $ mktool baz 0.0.1

  $ cat > dune-project <<EOF
  > (lang dune 3.25)
  > EOF
  $ workspace() {
  > cat > dune-workspace <<EOF
  > (lang dune 3.25)
  > (using unreleased 0.1)
  > (repository
  >  (name mock)
  >  (url "file://$(pwd)/mock-opam-repository"))
  > (tool_group
  >  (name grp)
  >  (tools $@)
  >  (lock_dir (repositories mock)))
  > EOF
  > }

The group is locked with "foo" at 0.0.1 and "bar":

  $ workspace "(foo (= 0.0.1))" bar
  $ dune tools lock grp
  Solution for _build/.tools.locks/grp
  
  Dependencies common to all supported platforms:
  - bar.0.0.1
  - foo.0.0.1

  $ dune exec foo
  foo 0.0.1

The version constraint of "foo" is changed without locking again. The old
version is not run:

  $ workspace "(foo (= 0.0.2))" bar
  $ dune exec foo
  File "_build/.tools.locks/grp/lock.dune", line 1, characters 0-0:
  Error: The lock dir is not sync with tool group "grp"
  Hint: run dune tools lock grp
  [1]

"bar" is removed from the group without locking again. The lock directory
still has it:

  $ workspace "(foo (= 0.0.1))"
  $ dune exec bar
  File "_build/.tools.locks/grp/lock.dune", line 1, characters 0-0:
  Error: The lock dir is not sync with tool group "grp"
  Hint: run dune tools lock grp
  [1]
  $ ls _build/.tools.locks/grp | grep bar
  bar.0.0.1.pkg

"baz" is added to the group without locking again. The lock directory does not
have it:

  $ workspace "(foo (= 0.0.1))" bar baz
  $ dune exec baz
  File "_build/.tools.locks/grp/lock.dune", line 1, characters 0-0:
  Error: The lock dir is not sync with tool group "grp"
  Hint: run dune tools lock grp
  [1]
