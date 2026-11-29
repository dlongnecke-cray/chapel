#!/usr/bin/env python3
import os
import sys

import overrides
from utils import memoize, check_valid_var


@memoize
def get():
    # The compiler sets this for '--no-builtin-runtime', which needs 'pic'.
    # It only changes the default, so explicit settings still take priority.
    default = os.environ.get("CHPLENV_LIB_PIC_DEFAULT") or "none"
    lib_pic_val = overrides.get("CHPL_LIB_PIC", default)
    check_valid_var("CHPL_LIB_PIC", lib_pic_val, ["none", "pic"])
    return lib_pic_val


def _main():
    lib_pic_val = get()
    sys.stdout.write("{0}\n".format(lib_pic_val))


if __name__ == "__main__":
    _main()
