" ----- RELOAD FILE WHEN REFOCUS
augroup reload_file_on_focus
    autocmd!
    autocmd BufEnter,FocusGained,WinEnter * checktime
augroup END


" ----- TAB NAMING
set tabline=%!TabLine()

function! TabLine()
    let line = ''
    for i in range(tabpagenr('$'))
        let line .= (i+1 == tabpagenr()) ? '%#TabLineSel#' : '%#TabLine#'
        let line .= '%' . (i + 1) . 'T'
        let line .= TabLabel(i + 1) . ' '
    endfor
    let line .= '%#TabLineFill#%T'
    return line
endfunction

function! s:TabNormalWins(n)
    let l:wins = []
    for l:w in range(1, tabpagewinnr(a:n, '$'))
        let l:winid = win_getid(l:w, a:n)
        if nvim_win_get_config(l:winid).relative !=# ''
            continue
        endif
        if getbufvar(winbufnr(l:winid), '&buftype') !=# ''
            continue
        endif
        call add(l:wins, l:winid)
    endfor
    return l:wins
endfunction

function! TabLabel(n)
    let l:wins = s:TabNormalWins(a:n)
    let l:wincount = len(l:wins)

    " Prefer the active window's buffer, but only if it's a real editing
    " window; otherwise fall back to the first real one, then to whatever the
    " active window holds (e.g. a tab showing only a file tree).
    let l:activewin = win_getid(tabpagewinnr(a:n), a:n)
    if index(l:wins, l:activewin) >= 0
        let l:bufnr = winbufnr(l:activewin)
    elseif l:wincount > 0
        let l:bufnr = winbufnr(l:wins[0])
    else
        let l:bufnr = tabpagebuflist(a:n)[tabpagewinnr(a:n) - 1]
    endif

    let l:bufname = bufname(l:bufnr)
    let l:bufmodified = getbufvar(l:bufnr, '&mod') == 1 ? '+' : ''
    let l:dirname = fnamemodify(l:bufname, ':p:h:t')
    let l:filename = fnamemodify(l:bufname, ':t')
    let l:window_info = l:wincount > 1 ? '['.l:wincount.']' : ''
    return ' ' . a:n . ':' . l:dirname . '/' . l:filename . l:window_info . l:bufmodified
endfunction


" ----- WIPE HIDDEN, SAVED BUFFERS (keeps the alternate one)
function! WipeoutInactiveBufs()
    let l:bufs = filter(getbufinfo(), {_, b -> b.hidden && !b.changed && b.bufnr != bufnr('#')})
    for l:buf in l:bufs
        execute 'bwipeout' l:buf.bufnr
    endfor
    echomsg len(l:bufs) . ' buffer(s) wiped out (preserved alternate)'
endfunction
command! -nargs=0 LsWipeInactive :call WipeoutInactiveBufs()


" ----- GO TO LAST LOCATION WHEN OPENING A BUFFER
augroup last_location
    autocmd!
    autocmd BufReadPost * if line("'\"") > 0 && line("'\"") <= line("$") | exe 'normal! g`"zz' | endif
augroup END
