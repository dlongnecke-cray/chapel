// A variable returned from inside of a 'manage' statement should still be
// deinitialized if 'exitContext' throws, since the caller never receives it.
module ReturnLocalWhenExitContextThrows {

  record r {
    var id: int;
    proc deinit() { writeln('deinit ', id); }
  }

  record throwsOnExit: contextManager {
    proc ref enterContext() ref { return this; }
    proc exitContext(in err: owned Error?) throws {
      throw new Error('thrown in exitContext');
    }
  }

  config const doReturn = true;

  proc test(): r throws {
    manage new throwsOnExit() as m {
      var x = new r(1);
      if doReturn then return x;
    }

    // Not reached. A 'return' after the 'manage' statement is required for
    // now, see 'ReturnOnlyInsideManage.chpl'.
    return new r(2);
  }

  proc main() {
    try { var y = test(); } catch e { writeln(e.message()); }
  }
}
