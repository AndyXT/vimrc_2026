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

if !isdirectory(expand('~/.vim/compiler'))
  echomsg 'creating compiler for clj-kondo'
  call mkdir(expand('~/.vim/compiler'))
  call writefile(['if exists("current_compiler")',
               \    '  finish',
               \    'endif',
               \    'let current_compiler="clj-kondo"',
               \    'if exists(":CompilerSet") != 2',
               \    '  command -nargs=* CompilerSet setlocal <args>',
               \    'endif',
               \    'CompilerSet errorformat=%f:%l:%c:\ Parse\ %t%*[^:]:\ %m,%f:%l:%c:\ %t%*[^:]:\ %m',
               \    'CompilerSet makeprg=clj-kondo\ --lint\ %',
               \    ],
               \  expand('~/.vim/compiler/clj-kondo.vim'))
endif

function! PackInit() abort
  packadd minpac
  call minpac#init()
  call minpac#add('k-takata/minpac', {'type': 'opt'})
  call minpac#add('junegunn/fzf')   " base plugin (fzf#run/fzf#wrap); binary comes from pacman
  call minpac#add('junegunn/fzf.vim')
  call minpac#add('alok/notational-fzf-vim')
  call minpac#add('tpope/vim-fugitive')
  call minpac#add('tpope/vim-sensible')
  call minpac#add('tpope/vim-commentary')
  call minpac#add('tpope/vim-eunuch')
  call minpac#add('tpope/vim-surround')
  call minpac#add('tpope/vim-unimpaired')
  call minpac#add('liuchengxu/vim-which-key')
  call minpac#add('LunarWatcher/auto-pairs')
  call minpac#add('vim-polyglot/vim-polyglot')
  call minpac#add('kennypete/vim-tene')
  call minpac#add('yegappan/lsp')
  call minpac#add('yegappan/taglist')
  call minpac#add('junegunn/vim-easy-align')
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
set nocompatible                " Use Vim defaults instead of 100% vi compatibility
set backspace=indent,eol,start  " more powerful backspacing
set background=dark
colorscheme wildcharm

" Use ripgrep for :grep / :lgrep. --vimgrep gives file:line:col:text per match.
if executable('rg')
  set grepprg=rg\ --vimgrep\ --smart-case
  set grepformat=%f:%l:%c:%m
endif

" notational-fzf-vim
let g:nv_search_paths = [expand('~/notes')]
let g:nv_main_directory = expand('~/notes')
let g:nv_create_if_no_results = 1
let g:nv_default_extension = '.md'

" Start interactive EasyAlign in visual mode (e.g. vipga)
xmap ga <Plug>(EasyAlign)
" Start interactive EasyAlign for a motion/text object (e.g. gaip)
nmap ga <Plug>(EasyAlign)

" save with ctrl-s
nnoremap <C-s> :w<CR>
inoremap <C-s> <cmd> execute 'write'<CR><esc>

" taglist toggle
nnoremap <silent> <leader>tl :TlistToggle<CR>

" copy to system clipboard
xnoremap <leader>y "+y
nnoremap <leader>y "+y
xnoremap <leader>p "+p
nnoremap <leader>p "+p

" fzf.vim mappings
" Use fd as fzf's file source (:Files, <C-p>). Honors .gitignore, includes
" hidden files but skips .git. :Rg already shells out to rg on its own.
if executable('fd')
  let $FZF_DEFAULT_COMMAND = 'fd --type f --hidden --follow --exclude .git'
endif
nnoremap <C-p> :Files<CR>
nnoremap <Leader>f :Files<CR>
nnoremap <Leader>b :Buffers<CR>
nnoremap <Leader>/ :Rg<CR>

" :Rg the word under the cursor (normal) or the visual selection (visual).
"nnoremap <leader>rg :Rg <C-r><C-w><CR>
" nnoremap <leader>rg <cmd>execute 'Rg ' . expand('<cword>')<CR>
" nnoremap <leader>rg <cmd>echo 'cword=[' . expand('<cword>') . ']'<CR>
nnoremap <leader>rg <cmd>call fzf#vim#grep('rg --column --line-number --no-heading --color=always --smart-case -- ' . shellescape(expand('<cword>')), fzf#vim#with_preview())<CR>
nnoremap <leader>rh <cmd>call fzf#vim#grep('rg --column --line-number --no-heading --color=always --smart-case --hidden -- ' . shellescape(expand('<cword>')), fzf#vim#with_preview())<CR>
xnoremap <leader>rg :<C-u>call <SID>RgVisual()<CR>
function! s:RgVisual() abort
  let l:save = getreginfo('"')          " preserve the unnamed register
  normal! gvy
  let l:query = substitute(getreg('"'), '\n\+$', '', '')
  call setreg('"', l:save)
  if !empty(l:query)
    execute 'Rg ' . l:query
  endif
endfunction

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

" yegappan/lsp: ty for types/completion/goto, ruff for lint/format/code actions.
" Both attach to python buffers; hover is disabled on ruff so K asks ty.
let g:lspServers = [
      \ #{name: 'clangd', filetype: ['c', 'cpp'], path: 'clangd',
      \   args: ['--background-index'] },
      \ #{name: 'rustlang', filetype: ['rust'], path: 'rust-analyzer', args: [],
      \   initializationOptions: #{
      \     inlayHints: #{
      \       typeHints: #{
      \         enable: v:true
      \       },
      \       parameterHints: #{
      \         enable: v:true
      \       }
      \     },
      \   },
      \   syncInit: v:true},
      \ #{name: 'ty', filetype: ['python'], path: 'ty', args: ['server']},
      \ #{name: 'ruff', filetype: ['python'], path: 'ruff', args: ['server'],
      \   features: #{hover: v:false}},
      \ #{name: 'clojurelang', filetype: ['clojure'], path: 'clojure-lsp', args: []},
      \ ]
" The plugin fires this once it has loaded (native packages load after vimrc):
autocmd User LspSetup call LspAddServer(g:lspServers)

" LSP mappings, only in buffers where a server is attached
augroup lspmaps
  autocmd!
  autocmd User LspAttached nnoremap <buffer> K          :LspHover<CR>
  autocmd User LspAttached nnoremap <buffer> gd         :LspGotoDefinition<CR>
  autocmd User LspAttached nnoremap <buffer> gr         :LspShowReferences<CR>
  autocmd User LspAttached nnoremap <buffer> <leader>rn :LspRename<CR>
  autocmd User LspAttached nnoremap <buffer> <leader>ca :LspCodeAction<CR>
  autocmd User LspAttached nnoremap <buffer> <leader>gq :LspFormat<CR>
  autocmd User LspAttached nnoremap <buffer> <leader>D  :LspDiagCurrent<CR>
  autocmd User LspAttached nnoremap <buffer> ]d         :LspDiag next<CR>
  autocmd User LspAttached nnoremap <buffer> [d         :LspDiag prev<CR>
augroup END

" cscope: lets <C-]> / :tag consult a cscope.out database (build one with
" `cscope -Rbq`). Complements LSP for C-style trees; harmless when the binary
" or database is absent. Needs the `cscope` package installed.
if has('cscope') && executable('cscope')
  set cscopetag                 " :tag and <C-]> search cscope as well as tags
  set cscopeprg=cscope
  set csto=0                    " check cscope db before the tags file
  set cscopeverbose
  " Auto-load a database: cscope.out in the cwd, else $CSCOPE_DB if set.
  if filereadable('cscope.out')
    silent cscope add cscope.out
  elseif !empty($CSCOPE_DB)
    silent cscope add $CSCOPE_DB
  endif
  " Queries live under <leader>s (+cscope) so which-key lists them; labels are
  " registered alongside the other leader groups below. <C-r><C-w> inserts the
  " word under the cursor, <C-r><C-f> the filename under it.
  nnoremap <leader>ss :cscope find s <C-r><C-w><CR>
  nnoremap <leader>sg :cscope find g <C-r><C-w><CR>
  nnoremap <leader>sc :cscope find c <C-r><C-w><CR>
  nnoremap <leader>st :cscope find t <C-r><C-w><CR>
  nnoremap <leader>sf :cscope find f <C-r><C-f><CR>
  nnoremap <leader>si :cscope find i ^<C-r><C-f>$<CR>
  nnoremap <leader>sd :cscope find d <C-r><C-w><CR>
endif

" vim-which-key: show key hints after pressing leader and waiting timeoutlen
nnoremap <silent> <leader> :<C-u>WhichKey "<Space>"<CR>
let g:which_key_map = {}
let g:which_key_map.f = 'files'
let g:which_key_map.b = 'buffers'
let g:which_key_map['/'] = 'ripgrep'
let g:which_key_map.n = 'notes (NV)'
let g:which_key_map.w = {'name': '+wiki', 'n': 'new note from [link]'}
let g:which_key_map.y = 'system yank'
let g:which_key_map.p = 'system paste'
let g:which_key_map.r = {'name': '+refactor', 'g': 'ripgrep word/selection', 'n': 'rename (LSP)', 'h': 'rg with hidden on'}
let g:which_key_map.c = {'name': '+code', 'a': 'code action (LSP)'}
let g:which_key_map.g = {'name': '+goto/format', 'q': 'format buffer (LSP)'}
let g:which_key_map.t = {'name': '+taglist', 'l': 'Toggle Tag list Window'}
if has('cscope') && executable('cscope')
  let g:which_key_map.s = {'name': '+cscope', 's': 'symbol', 'g': 'definition',
        \ 'c': 'callers', 't': 'text', 'f': 'file', 'i': 'includers',
        \ 'd': 'callees'}
endif
" Native packages join 'runtimepath' after the vimrc is sourced, so defer
" registration until startup is complete:
augroup whichkey
  autocmd!
  autocmd VimEnter * call which_key#register("\<Space>", 'g:which_key_map')
augroup END
