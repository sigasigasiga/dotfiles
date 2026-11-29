" In the standard Vim C++ syntax file `export` is `cppModule`, which is
" linked to `Include`. Since `export` doesn't include anything and is more
" like `pub` in Rust, it must be highlighted differently
syn keyword cppExport export
hi def link cppExport Keyword
