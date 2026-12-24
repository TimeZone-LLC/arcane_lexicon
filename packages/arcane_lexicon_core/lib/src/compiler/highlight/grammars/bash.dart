import '../../../model/token.dart';
import '../mode.dart';

const String _keywords =
    'if then else elif fi for while until in do done case esac function select';

const String _builtIns =
    'break cd continue eval exec exit export getopts hash pwd readonly return '
    'shift test times trap umask unset alias bind builtin caller command '
    'declare echo enable help let local logout mapfile printf read readarray '
    'source type typeset ulimit unalias set shopt autoload bg bindkey bye cap '
    'chdir clone comparguments compcall compctl compdescribe compfiles '
    'compgroups compquote comptags comptry compvalues dirs disable disown '
    'echotc echoti emulate fc fg float functions getcap getln history integer '
    'jobs kill limit log noglob popd print pushd pushln rehash sched setcap '
    'setopt stat suspend ttyctl unfunction unhash unlimit unsetopt vared wait '
    'whence where which zcompile zformat zftp zle zmodload zparseopts zprof '
    'zpty zregexparse zsocket zstyle ztcp chcon chgrp chown chmod cp dd df dir '
    'dircolors ln ls mkdir mkfifo mknod mktemp mv realpath rm rmdir shred sync '
    'touch truncate vdir b2sum base32 base64 cat cksum comm csplit cut expand '
    'fmt fold head join md5sum nl numfmt od paste ptx pr sha1sum sha224sum '
    'sha256sum sha384sum sha512sum shuf sort split sum tac tail tr tsort '
    'unexpand uniq wc arch basename chroot date dirname du env expr factor '
    'groups hostid id link logname nice nohup nproc pathchk pinky printenv '
    'readlink runcon seq sleep stdbuf stty tee timeout tty uname unlink uptime '
    'users who whoami yes';

Grammar bashGrammar() {
  // Built in two steps, since a variable can stand in its own default value.
  final List<Mode> inBraces = <Mode>[Mode.self];
  final Mode variable = Mode(
    kind: TokenKind.variable,
    variants: <Mode>[
      Mode(begin: r'\$[\w\d#@][\w\d_]*(?![\w\d])(?![$])'),
      Mode(begin: r'\$\{', end: r'\}', contains: inBraces),
    ],
  );
  inBraces.add(Mode(begin: ':-', contains: <Mode>[variable]));

  final Mode substitution = Mode(
    kind: TokenKind.subst,
    begin: r'\$\(',
    end: r'\)',
    contains: <Mode>[backslashEscape],
  );
  final Mode quoted = Mode(
    kind: TokenKind.string,
    begin: '"',
    end: '"',
    contains: <Mode>[backslashEscape, variable, substitution],
  );
  substitution.contains.add(quoted);

  Mode shebang(String begin) =>
      Mode(kind: TokenKind.meta, begin: begin, end: r'$', onlyAtStart: true);

  return Grammar(
    Mode(
      keywordPattern: r'\b[a-z][a-z0-9._-]+\b',
      keywords: const <TokenKind, String>{
        TokenKind.keyword: _keywords,
        TokenKind.literal: 'true false',
        TokenKind.builtIn: _builtIns,
      },
      contains: <Mode>[
        shebang(r'^#![ ]*\/.*\b(fish|bash|zsh|sh|csh|ksh|tcsh|dash|scsh)\b.*'),
        shebang(r'^#![ ]*\/'),
        Mode(
          kind: TokenKind.function,
          begin: r'\w[\w\d_]*\s*\(\s*\)\s*\{',
          returnBegin: true,
          contains: <Mode>[Mode(kind: TokenKind.title, begin: r'\w[\w\d_]*')],
        ),
        Mode(
          begin: r'\$?\(\(',
          end: r'\)\)',
          contains: <Mode>[
            Mode(kind: TokenKind.number, begin: r'\d+#[0-9a-f]+'),
            decimalNumber,
            variable,
          ],
        ),
        hashComment,
        Mode(
          begin: r'<<-?\s*(?=\w+)',
          starts: Mode(
            contains: <Mode>[
              Mode(
                kind: TokenKind.string,
                begin: r'(\w+)',
                end: r'(\w+)',
                endsAsBegun: true,
              ),
            ],
          ),
        ),
        Mode(begin: r'(\/[a-z._-]+)+'),
        quoted,
        Mode(begin: r'\\"'),
        Mode(kind: TokenKind.string, begin: "'", end: "'"),
        Mode(begin: r"\\'"),
        variable,
      ],
    ),
  );
}
