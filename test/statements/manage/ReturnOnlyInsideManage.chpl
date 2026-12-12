// A function should be able to have its only 'return' inside of a 'manage'
// statement. Nothing here can throw.
module ReturnOnlyInsideManage {

  record manager: contextManager {
    proc ref enterContext() ref { return this; }
    proc exitContext(in err: owned Error?) { }
  }

  proc test(): int {
    manage new manager() as m {
      return 1;
    }
  }

  proc main() {
    writeln(test());
  }
}
