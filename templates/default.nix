{
  org = {
    path = ./org;
    description = "Org documents exported with pandoc (Eisvogel) or LaTeX";
  };
  cpp = {
    path = ./cpp;
    description = "C++ project built with CMake and Clang";
  };
  rust = {
    path = ./rust;
    description = "Rust project using rust-overlay";
  };
  android = {
    path = ./android;
    description = "FHS environment for building Android (AOSP)";
  };
  agl = {
    path = ./agl;
    description = "FHS environment for building Yocto / Automotive Grade Linux";
  };
}
