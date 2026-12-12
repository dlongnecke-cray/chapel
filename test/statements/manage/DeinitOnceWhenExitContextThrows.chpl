// Variables declared in the scopes enclosing a 'manage' statement should be
// deinitialized exactly once when an error is thrown out of 'exitContext'.
// See #29430.
module DeinitOnceWhenExitContextThrows {

  record r {
    var id: int;
    proc deinit() { writeln('deinit ', id); }
  }

  // Rethrows an error thrown by the managed block.
  record rethrows: contextManager {
    proc ref enterContext() ref { return this; }
    proc exitContext(in err: owned Error?) throws { if err then throw err; }
  }

  // Throws an error of its own even if the managed block did not.
  record throwsOnExit: contextManager {
    proc ref enterContext() ref { return this; }
    proc exitContext(in err: owned Error?) throws {
      throw new Error('thrown in exitContext');
    }
  }

  // The managed block throws and the manager rethrows.
  proc test0() throws {
    writeln('T0');
    var x = new r(0);
    manage new rethrows() as m {
      throw new Error('thrown in manage');
    }
  }

  // Only 'exitContext' throws.
  proc test1() throws {
    writeln('T1');
    var x = new r(1);
    manage new throwsOnExit() as m {
      writeln('in manage');
    }
  }

  // Variables in more than one enclosing scope, including a loop body.
  proc test2() throws {
    writeln('T2');
    var x = new r(2);
    for i in 3..3 {
      var y = new r(i);
      manage new rethrows() as m {
        throw new Error('thrown in manage');
      }
    }
  }

  // The error is handled by a 'try' in a non-throwing procedure.
  proc test3() {
    writeln('T3');
    var x = new r(4);
    try {
      var y = new r(5);
      manage new rethrows() as m {
        throw new Error('thrown in manage');
      }
    } catch e {
      writeln(e.message());
    }
  }

  // More than one manager.
  proc test4() throws {
    writeln('T4');
    var x = new r(6);
    manage new rethrows() as m1, new rethrows() as m2 {
      throw new Error('thrown in manage');
    }
  }

  proc main() {
    try { test0(); } catch e { writeln(e.message()); }
    try { test1(); } catch e { writeln(e.message()); }
    try { test2(); } catch e { writeln(e.message()); }
    test3();
    try { test4(); } catch e { writeln(e.message()); }
  }
}
