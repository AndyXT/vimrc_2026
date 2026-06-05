" Plugins are managed by minpac (native packages under ~/.vim/pack/minpac/).
" :PackUpdate installs/updates everything, :PackClean removes unlisted plugins.
" minpac itself only loads when those commands run; the plugins load natively.

" Bootstrap: on a fresh machine, clone minpac and install all plugins
if !isdirectory(expand('~/.vim/pack/minpac/opt/minpac'))
  echomsg 'Bootstrapping minpac...'
  call system('git clone https://github.com/k-takata/minpac.git '
        \ . shellescape(expand('~/.vim/pack/minpac/opt/minpac')))
  autocmd VimEnter * PackUpdate
endif

function! PackInit() abort
  packadd minpac
  call minpac#init()
  call minpac#add('k-takata/minpac', {'type': 'opt'})
  call minpac#add('junegunn/fzf.vim')
  call minpac#add('alok/notational-fzf-vim')
  call minpac#add('tpope/vim-fugitive')
  call minpac#add('tpope/vim-sensible')
  call minpac#add('tpope/vim-commentary')
  call minpac#add('tpope/vim-eunuch')
  call minpac#add('tpope/vim-surround')
  call minpac#add('liuchengxu/vim-which-key')
endfunction

command! PackUpdate call PackInit() | call minpac#update()
command! PackClean  call PackInit() | call minpac#clean()
command! PackStatus call PackInit() | call minpac#status()

" Must be set before any <leader> mappings are defined
let mapleader = ' '

set hidden
set timeoutlen=500   " ms before which-key popup appears
set relativenumber
set mouse=a

" notational-fzf-vim
let g:nv_search_paths = [expand('~/notes')]
let g:nv_main_directory = expand('~/notes')
let g:nv_create_if_no_results = 1
let g:nv_default_extension = '.md'

" save with ctrl-s
nnoremap <C-s> :w<CR>

" fzf.vim mappings
nnoremap <C-p> :Files<CR>
nnoremap <Leader>f :Files<CR>
nnoremap <Leader>b :Buffers<CR>
nnoremap <Leader>/ :Rg<CR>

" notational-fzf-vim
nnoremap <Leader>n :NV<CR>

" Minimal [link] wiki: surround a phrase with brackets (e.g. viwS]),
" then <leader>wn creates the note and <CR> follows the link.

" Create new wiki note from word or phrase between single square brackets:
nnoremap <leader>wn yi]:call writefile([], expand('~/notes/') . @" . '.md')<CR>:echo 'Created: ' . expand('~/notes/') . @" . '.md'<CR>

" Follow a [link] with <CR> in markdown buffers (buffer-local, so quickfix
" and other special windows keep their normal Enter behavior). suffixesadd
" and path let gf resolve [name] -> ~/notes/name.md from anywhere.
augroup wikilinks
  autocmd!
  autocmd FileType markdown nnoremap <buffer> <CR> vi[gf
  autocmd FileType markdown setlocal suffixesadd+=.md
  autocmd FileType markdown setlocal path+=~/notes
augroup END

" vim-which-key: show key hints after pressing leader and waiting timeoutlen
nnoremap <silent> <leader> :<C-u>WhichKey "<Space>"<CR>
let g:which_key_map = {}
let g:which_key_map.f = 'files'
let g:which_key_map.b = 'buffers'
let g:which_key_map['/'] = 'ripgrep'
let g:which_key_map.n = 'notes (NV)'
let g:which_key_map.w = {'name': '+wiki', 'n': 'new note from [link]'}
" Native packages join 'runtimepath' after the vimrc is sourced, so defer
" registration until startup is complete:
augroup whichkey
  autocmd!
  autocmd VimEnter * call which_key#register("\<Space>", 'g:which_key_map')
augroup END
