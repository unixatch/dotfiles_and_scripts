" Tabular didn't load
if !exists(':Tabularize') | finish | endif

" Necessary thing to do
" Make line wrapping possible by resetting the 'cpo' option, first saving it
let s:save_cpo = &cpo
set cpo&vim

" Align properties in an object
AddTabularPattern properties /:\zs/l1c0

" Align unions
AddTabularPattern unions /|/l1c1

" Restore the saved value of 'cpo'
let &cpo = s:save_cpo
unlet s:save_cpo

