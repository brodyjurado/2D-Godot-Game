#!/usr/bin/env python
import os
import sys

env = SConscript("godot-cpp/SConstruct", {"api_version": "4.8"})

env.Append(CPPPATH=["src/"])
sources = Glob("src/*.cpp")

library = env.SharedLibrary(
    "project/bin/libdodge{}{}".format(env["suffix"], env["SHLIBSUFFIX"]),
    source=sources,
)

Default(library)