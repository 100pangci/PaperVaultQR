"""PyInstaller runtime hook: let pyzbar find the bundled libzbar.

pyzbar locates zbar on Linux via ctypes.util.find_library("zbar"), which
only consults the system ldconfig cache and compiler search paths. When
the app is frozen with PyInstaller the shared library lives inside
sys._MEIPASS, so patch find_library to look there first, then fall back
to the original implementation for source runs and non-zbar lookups.
"""

import os
import sys

import ctypes.util

_original_find_library = ctypes.util.find_library


def _find_library(name):
    if name == "zbar" and getattr(sys, "frozen", False):
        meipass = getattr(sys, "_MEIPASS", "")
        for libname in ("libzbar.so.0", "libzbar.so"):
            candidate = os.path.join(meipass, libname)
            if os.path.exists(candidate):
                return candidate
    return _original_find_library(name)


ctypes.util.find_library = _find_library
