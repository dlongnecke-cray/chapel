// An outer variable that is the source of an elided copy inside of a 'manage'
// statement should not be deinitialized again when 'exitContext' throws.
module CopyElisionWhenExitContextThrows {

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

  proc test() throws {
    var x = new r(1);
    manage new throwsOnExit() as m {
      // The copy is elided, so only 'y' should be deinitialized.
      var y = x;
      return;
    }
  }

  proc main() {
    try { test(); } catch e { writeln(e.message()); }
  }
}
