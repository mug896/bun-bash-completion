_init_comp_wordbreaks()
{
    if [[ $PROMPT_COMMAND =~ ^:[^\;]+\;COMP_WORDBREAKS ]]; then
        [[ $PROMPT_COMMAND =~ ^:\ ([^;]+)\; ]]
        [[ ${BASH_REMATCH[1]} != "${COMP_WORDS[0]}" ]] && eval "${PROMPT_COMMAND%%$'\n'*}"
    fi
    if ! [[ $PROMPT_COMMAND =~ ^:[^\;]+\;COMP_WORDBREAKS ]]; then
        PROMPT_COMMAND=": ${COMP_WORDS[0]};COMP_WORDBREAKS=${COMP_WORDBREAKS@Q};\
        "$'PROMPT_COMMAND=${PROMPT_COMMAND#*$\'\\n\'}\n'$PROMPT_COMMAND
    fi
}
_bun_completions_ov()
{
    local -A ov

    ov[--backend]=$'hardlink\nsymlink\ncopyfile'
    ov[--shell]=$'bun\nsystem'
    ov[--watch-kill-signal]=$'
SIGHUP\nSIGINT\nSIGQUIT\nSIGILL\nSIGTRAP\nSIGABRT\nSIGBUS   
SIGFPE\nSIGKILL\nSIGUSR1\nSIGSEGV\nSIGUSR2\nSIGPIPE\nSIGALRM
SIGTERM\nSIGSTKFLT\nSIGCHLD\nSIGCONT\nSIGSTOP\nSIGTSTP\nSIGTTIN
SIGTTOU\nSIGURG\nSIGXCPU\nSIGXFSZ\nSIGVTALRM\nSIGPROF\nSIGWINCH
SIGIO\nSIGPWR\nSIGSYS\nSIGRTMIN'
    ov[--install]=$'auto\nfallback\nforce'
    ov[--dns-result-order]=$'verbatim\nipv4first\nipv6first'
    ov[--unhandled-rejections]=$'strict\nthrow\nwarn\nnone\nwarn-with-error-code'
    ov[--extension-order]=".tsx,.ts,.jsx,.js,.json"
    ov[--jsx-runtime]=$'automatic\nclassic\npreserve'
    ov[--linker]=$'isolated\nhoisted'
    ov[--cpu]=$'x64\narm64'
    ov[--os]=$'linux\ndarwin'
    ov[--libc]=$'glibc\nmusl'
    ov[--target]=$'browser\nbun\nnode'
    ov[--sourcemap]=$'linked\ninline\nexternal\nnone'
    ov[--legal-comments]=$'none\ninline\neof\nlinked\nexternal'
    ov[--format]=$'esm\ncjs\niife'
    ov[--packages]=$'external\nbundle'
    ov[--tree-shaking]=$'true\nfalse'
    ov[--omit]=$'dev\noptional\npeer'
    ov[--explain]=$'json\nguards\nguards-json\ntrim'
    ov[--abs-paths]=$'code\nlog\nmetafile'
    ov[--react]=$'tailwind\nshadcn'
    ov[--coverage-reporter]=$'text\nlcov'
    ov[--reporter]=$'junit\ndots'
    ov[--reporter-junit-suites]=$'nested\nflat'
    ov[--environment]=$'node\njsdom\nhappy-dom'

    [[ -n ${ov[$preo]} ]] && words=${ov[$preo]}
}
_bun_completions_pm()
{
    if [[ $cur == -* ]]; then
        case $cmd3 in
            pack)words=$'--dry-run\n--destination\n--filename\n--ignore-scripts\n--gzip-level\n--quiet' ;;
            bin) words="-g" ;;
            ls) words=$'--all\n--trusted\n--prod\n-g' ;;
            diff) words=$'--stat\n--name-only\n--json\n-U' ;;
            licenses) words=$'--json\n--prod\n--dev\n--long\n--filter' ;;
            cache) words=$'--max-age\n--dry-run' ;;
            trust) words=$'--all\n--dry-run' ;;
        esac
    else
        if [[ -z $cmd3 ]]; then
            words=$( <<< $help sed -En 's/^\s{,5}bun pm ([[:alnum:]_-]+).*/\1/p')
        elif [[ $cmd3 == $prev ]]; then
            case $cmd3 in
                cache) words=$'rm\nprune\npack\nunpack' ;;
                pkg) words=$'get\nset\ndelete\nfix' ;;
                version) 
                    words=$'patch\nminor\nmajor\npremajor\npreminor\nprepatch\nprerelease\nfrom-git' ;;
            esac
        fi
    fi
}
_bun_completions()
{
    _init_comp_wordbreaks
    [[ $COMP_WORDBREAKS != *","* ]] && COMP_WORDBREAKS+=","

    local IFS=$' \t\n' cmd=$1 cmd2 cmd3 words help i v
    local cur cur_o prev prev_o preo subcoms options
    local comp_line2=${COMP_LINE:0:$COMP_POINT}

    cur=${COMP_WORDS[COMP_CWORD]} cur_o=$cur
    [[ ${comp_line2: -1} = " " || $COMP_WORDBREAKS == *"$cur"* ]] && cur=""
    prev=${COMP_WORDS[COMP_CWORD-1]} prev_o=$prev
    [[ $prev == [,=] ]] && prev=${COMP_WORDS[COMP_CWORD-2]}
    for ((i = COMP_CWORD - 1; i > 0; i--)); do
        [[ ${COMP_WORDS[i]} == -* ]] && { preo=${COMP_WORDS[i]}; break ;}
    done

    help=$( $cmd --help 2>&1)
    subcoms=$( <<< $help sed -En '/Commands:/,/Flags:/{ //d; s/^\s{,5}([[:alnum:]]+).*/\1\n/p }')$'\ncompletions'
    for (( i=1; i < COMP_CWORD; i++)) do
        for v in $subcoms; do
            if [[ ${COMP_WORDS[i]} == $v ]]; then
                cmd2=${COMP_WORDS[i]}
                if [[ $cmd2 == pm && $COMP_CWORD > $((i+1)) ]]; then
                    cmd3=${COMP_WORDS[i+1]}
                fi
                break 2
            fi
        done
    done
    [[ -n $cmd2 ]] && help=$( $cmd $cmd2 --help 2>&1 )
    options=$( <<< $help sed -En '/^[ ]{,10}--?[[[:alnum:]]/{ s/, -/\a-/g;
        tR; :R s/^[ ]{,10}(--?[[[:alnum:]][][[:alnum:]._+-]*=?)[^\a]*/\1\n/; T;
        s/(\a(--?[[[:alnum:]][][[:alnum:]._+-]*=?)[^\a]*)/\2\n/g; s/\[=|\n[^\n]*$//g; p }')

    if [[ $cmd2 == remove && $prev == remove ]]; then
        words=$'ts-node\nzod'
    elif [[ $cmd2 == add && $prev == add ]]; then
        words=$'zod'
    fi
    if [[ $cur == -* ]]; then
        words=$options
        case $cmd2 in 
            upgrade) words="--canary" ;;
            repl) words=$'--help\n-h\n--eval\n-e\n--print\n-p\n--preload\n-r\n--smol\n--config\n-c\n--cwd\n--env-file\n--no-env-file' ;;
        esac
    elif [[ -z $cmd2 ]]; then
        words=$subcoms
    fi
    [[ $cmd2 == pm ]] && _bun_completions_pm
    if [[ $cur_o == @(=|,) || $prev_o == @(=|,) || $prev == -* ]]; then
        _bun_completions_ov
    fi

    if ! declare -p COMPREPLY &> /dev/null; then
        words=$( <<< $words sed -E 's/^[ \t]+|[ \t]+$//g' )
        IFS=$'\n' COMPREPLY=($(compgen -W "$words" -- "$cur"))
    fi
    [[ ${COMPREPLY: -1} == "=" ]] && compopt -o nospace
}

complete -o default -o bashdefault -F _bun_completions bun bunx


