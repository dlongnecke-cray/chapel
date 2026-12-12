// An outer variable that is the source of an elided copy inside of a 'try'
// should not be deinitialized again when the 'try' propagates an error.
module CopyElisionInTryThatThrows {

  record r {
    var id: int;
    proc deinit() { writeln('deinit ', id); }
  }

  proc throwError() throws {
    throw new Error('thrown in try');
  }

  proc test() throws {
    var x = new r(1);
    try {
      // The copy is elided, so only 'y' should be deinitialized.
      var y = x;
      throwError();
    }
  }

  proc main() {
    try { test(); } catch e { writeln(e.message()); }
  }
}
