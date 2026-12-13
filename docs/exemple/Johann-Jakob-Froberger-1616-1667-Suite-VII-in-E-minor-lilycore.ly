\version "2.26.0"
\include "italiano.ly"
#(set-global-staff-size 16)

% Preambules
\header {
  title = "Suite VII in E minor"
  subtitle = "(first suite from second book of music edited in 1656)"
  composer = "Johann Jakob Froberger (1616 -- 1667)"
  % Mutopia Stuff
  date = "1656"
  mutopiatitle = "Suite VII in E minor"
  mutopiacomposer = "FrobergerJJ"
  mutopiainstrument = "Harpsichord"
  source = "Schott"
  style = "Baroque"
  copyright = "Public Domain"
  maintainer = "Alexandre BenÃ©teau"
  maintainerEmail = "alexandre-beneteau@fr.st"
  maintainerWeb = "http://www.alexandre-beneteau.fr.st/"

 footer = "Mutopia-2013/02/21-353"
 tagline = \markup { \override #'(box-padding . 1.0) \override #'(baseline-skip . 2.7) \box \center-column { \small \line { Sheet music from \with-url "http://www.MutopiaProject.org" \line { \concat { \teeny www. \normalsize MutopiaProject \teeny .org } \hspace #0.5 } â€¢ \hspace #0.5 \italic Free to download, with the \italic freedom to distribute, modify and perform. } \line { \small \line { Typeset using \with-url "http://www.LilyPond.org" \line { \concat { \teeny www. \normalsize LilyPond \teeny .org }} by \concat { \maintainer . } \hspace #0.5 Reference: \footer } } \line { \teeny \line { This sheet music has been placed in the public domain by the typesetter, for details \concat { see: \hspace #0.3 \with-url "http://creativecommons.org/licenses/publicdomain" http://creativecommons.org/licenses/publicdomain } } } } }
}

% General macros
Up =  { \stemUp \tieUp }
Down =  { \stemDown \tieDown }
gomd =  { \change Staff = md }
gomg =  { \change Staff = mg }

% Allemande
global =  {
  \time 4/4 \key mi \minor \partial 8
}

sop =  \relative do'' {
  \global
  \voiceOne
  sol8
  sol2 r8 si8[ mi,8. fad16]
  sol2 fad ~
  fad4 mi ~ mi8 fad16 dod re4 ~
  re8 mi do4 si16 si[( do re)] mi8 fad
  sol4. la8 si2 ~
  si4 la sol2
  fad4 sol8. la16 r8 mi'[ si8. dod16]
  re8 mi16 re dod8. dod16 re2 ~
  re4. do8 si2 ~
  \barNumberCheck #10
  si4 la sol2
  fad4 ~ fad8 sold32 la si16 r8 dod ~ dod la ~
  la la sol!4 fad2
  mi re8 la' lad8. lad16
  si2 r8 fad'[ dod8. mi16]
  re8 re[ sol,8. la16] si4 la
  sol2 sol4. \bar ":..:"
  % Second part
  \barNumberCheck #16
  si8
  <<
    { <si sol>4 ~ si16 si_([ la sol)] la4~ \once\shiftOn la8 la ~
      la si16 do sold8. sold16 la4. sol8 }
    \\
    { s4 s2 \once\stemUp re'4
      la s2.}
  >>
  fad2 ~ fad16 fad mi8 fa4 ~
  fa8. fa16 mi4 re ~ re
  mi2 fad4 sol
  la ~ la16 si la si do8. do16 si8. sol'16
  dod,8. dod16 re8 mi fa2 ~
  fa4 ~ fa8 mi16 mi <dod mi>4 ~ mi8 re ~
  re4 <la do> si2 ~
  si4 la la ~ la8 sold
  la8 ~ la32[ la_( si do?)] re8. do16 si8 s mi,8. re16
  do4 r16 la'8 si32 do red,8 si' ~ si32 si dod re? mi8
  s sol, la16[ si32 la] sol8 ~ sol sol fad4
  mi2 mi4.\fermata s8
  \bar ":|."
}

alt =  \relative do' {
  \global
  \voiceTwo
  s8
  <si mi>2 s
  r8 mi8[ si8. dod16] red2
  r8 si4. s4 si ~
  si8. si16 si8 la s2
  si2 r8 mi[ si8. dod16]
  re8 dod fad4 ~ fad8 fad mi4
  re do! si'2
  s2 r8 si8[ fad8. sol16]
  \barNumberCheck #9
  <<
    {\once\stemDown la4 la s2
     s2 la,8\rest mi'_[ si8. dod16]}
    \\
    {r8 re4. sol2
     fad2~ \stemUp\once\shiftOn fad8 mi^~ mi4 \stemNeutral }
  >>
  dod4 s mid ~ mid16 fad8. ~
  fad8 fad fad mi re2
  re4 dod re mi
  \barNumberCheck #14
  r8 fad[ re8. mi16] fad2
  << { s2 \once\shiftOn r16 fad sol8 \once\shiftOn sol8. fad16 }
     \\
     { fad4 re ~ re2 }
   >>
  s2 <si re>4.
  % Second part
  s8
  re2 r8 re4.
  \once\shiftOn re4 re r mi
  r8 re8[ \gomg \stemNeutral fad,8. la16] \gomd \stemDown si8. dod16 ~ dod dod re8 ~
  re8. re16 re8 dod re4 si ~
  si16 si la16. sol32 do4 do8 re16 do si8 do16 re
  re4 ~ re la'8. la16 sol4
  la2 la4 r16 la si do
  \Up \shiftOn sib4 ~ sib16 sib8. la4 ~ la16 la8. ~
  la16 sold la si s4 s4. mi,8
  do mi ~ mi4 mi ~ \autoBeamOff mi8. re16
  \autoBeamOn \Down dod8 s8 r16 re8. re8 ~ re32[ si^( do re)] s4
  do8 \gomg \stemNeutral la \gomd \stemDown s4 red s
  r8 mi ~ mi8. mi16 ~ mi8 mi mi8. red16
  s2
}

ten =  \relative do {
  \global
  \voiceOne
  s8
  mi1
  mi2 r8 si'8[ fad8. la16]
  sol4 ~ sol8 la16 mi fad2
  mi4 ~ mi8. fad16 sol4 sol8 la
  s1*2
  s2 si~
  si8[ si~] si[ lad] si2
  s1*2
  lad8 fad si4 ~ si la8. si16
  dod2 s
  r16 mi,16 fad sol la8 sol fad4 dod'
  re2 dod
  si s
  sol4 re8 sol s2
  sol s
  r4 si r8 la4.
  s1
  r4 la8. sol16 fad8. re16 sol4 ~
  sol16 sol fad16. mi32 la4 la si
  r8 re,8 la'4 re re
  la2 r16 la si do re4
  \gomd
  \Down r16 re mi fa sol4 ~ sol16 sol fa mi fa8. re16
  mi4 ~ mi8 mi ~ mi mi re mi16 si
  do4 ~ do do ~ do16 si8.
  \gomg
  \Up la8 s8 s4 s r8 si
  mi,4 <mi la> <fad la> sol
  s2 r4 si
  mi, si8. mi16 <sold si>4.\fermata s8
}

bas =  \relative do, {
  \global
  \voiceTwo
  s8
  r2 mi ~
  mi si' ~
  si si4 ~ si8 do16 la
  sold4 la mi2
  r16 si'[( do re]) mi8 fad sol2
  fad4. fad8 si4 dod8. si32 dod
  r8 si,8[ mi8. fad16] sol2
  fad2 si,
  fad sol8 sol'[si,8. dod16]
  red8 mi fad mi16. red32 mi2
  mi4 re dod2 ~
  dod r8 \stemNeutral re[ fad,8. sol16]
  \stemDown la2 re4 dod
  si2 lad si re4 \stemNeutral re, \stemDown
  r8 sol4. ~ sol
  % Second part
  r8
  r sol4. fad2
  si dod
  re sol,
  la si4 ~ si8. sol16
  do4 ~ do16 do si16. la32 re4 sol,
  fad2 fad4 sol8 sol'
  sol4 fa8 mi re2
  \stemNeutral sol la
  la, sold
  la4 ~ la16 la sol16. fa32 mi8 re mi4
  \stemDown fad2 sold
  la4 do si2
  \stemNeutral la \stemDown si
  r8 mi,4. ~ mi_\fermata s8
}

md =  { \simultaneous { \alt \sop } }
mg =  { \simultaneous { \bas \ten } }

% Généré automatiquement par lilypond/generer_paroles.py.
% Ne pas éditer à la main : modifier regles.txt puis relancer le script.
parolesAutoA = \lyricmode {
  "z"8 |
  "(obhz)"2 "a"8 "t"8 "h"8. "c"16 |
  "(oz)"8 "h"8 "b"8. "↹"16 "(i’c)"8 "b"8 "⥔"8. "é"16 |
  "."8 "b"8 "h"8 "é"16 "o"16 "(i⥔)"8 "c"16 "↹"16 "(bd)"8 "a"16 "e"16 |
  "(wo)"8 "h"16 "b"16 "(eb⇁)"8 "é"16 "⥔"16 "(a.b)"16 "b"16 "⇁"16 "d"16 "(.h)"8 "(éc)"8 |
  "(bz)"16 "i"16 "a"16 "u"16 "o"8 "(⥔⥎)"8 "(.t)"8 "h"8 "b"8. "↹"16 |
  "(⥔d)"8 "↹"8 "(c⥎)"8 "⥔"8 "(bz)"8 "c"8 "(↹h)"8. "b"32 "↹"32 |
  "(dc)"8 "i"8 "(o⇁z)"8. "(⥔⥎)"16 "(.bt)"8 "r"8 "t"8. "g"16 |
  "(⥔n)"8 "(br)"16 "n"16 "g"8 "4"16 "g"16 "(ibn)"8 "t"8 "c"8. "z"16 |
  "(u⥎n)"8 "d"8 "⥎"8 "s"8 "(ozt)"8 "."8 "i"8. "j"16 |
  "(,c)"8 "o"8 "(⥔⥎)"8 "o"16. ","32 "(oz)"8 "h"8 "b"8. "↹"16 |
  "(o4↹c)"8 "⥔"8 "(ub)"8 "ƒ"32 "⥎"32 "t"16 "(j6)"8 "g"8 "é"16 "c"16 "⥎"16 "b"16 |
  "↹"8 "(c⥎)"8 "(cz)"8 "h"8 "(dc)"8 "u"8 "u"8. "o"16 |
  "(edh)"16 "o"16 "⥔"16 "."16 "(é↹)"8 "."8 "(u⥔d)"8 "⥎"8 "(j↹h⥤)"8. "⥤"16 |
  "(idt)"8 "c"8 "d"8. "h"16 "(⥢↹c)"8 "⥙"8 "g"8. "r"16 |
  "(ibcn)"8 "n"8 "(dz)"8. "⥎"16 "(ut)"16 "c"16 "z"8 "(iz⥎)"8. "c"16 |
  "(.z)"8 "o"8 "u"8 "."8 "(bdz)"4. "t"8 |
  "(.dzt)"8 "o"8. "t"16 "⥎"16 "z"16 "(u⥎)"8 "d"8 "n"8 "⥎"8 |
  "(id⥎)"8 "t"16 "s"16 "(bdƒ)"8. "ƒ"16 "(j⥎)"8 "é"8 "h"8 "z"8 |
  "(uc)"8 "d"8 "⥔"8. "é"16 "(ob)"16 "c"16 "h"16 "↹"16 "6"16 "↹"16 "d"8 |
  "e"8. "(d6)"16 "(édh)"8 "↹"16 "."16 "(i⥔d)"8. "u"16 "(.b)"8. "o"16 |
  "(ah)"16 "(.b)"16 "(⥔é)"16. "(o.)"32 "(é⇁)"16 "a"16 "i"16. "e"32 "(ué⇁c)"8 "d"16 "⇁"16 "(obz)"8 "⇁"16 "d"16 |
  "(ud⥎)"8 "u"8 "é"16 "t"16 "⥎"16 "t"16 "(ud⥎s)"8. "(⥎s)"16 "(odzt)"8 "."16 "v"16 |
  "(.é⥎g)"8. "g"16 "(⥣n)"8 "(or)"8 "(u⥎⥥)"16 "é"16 "b"16 "à"16 "d"16 "⥎"16 "t"16 "s"16 |
  "(.⥤)"16 "d"16 "h"16 "6"16 "z"16 "⥤"16 "r"16 "r"16 "(é⥎gr)"16 "z"16 "6"16 "h"16 "6"16 "⥎"16 "n"16 "d"16 |
  "(eh)"16 "ƒ"16 "⥎"16 "t"16 "(⥎s)"8 "h"8 "(wt)"8 "h"8 "d"8 "h"16 "b"16 |
  "(e⇁)"8 "h"8 "⥎"16 "e"16 "o"16. "3"32 "(a⇁h⥎)"8 "i"8 "a"16 "b"16 "ƒ"16 "d"16 |
  "(ué↹⥎)"32*5 "⥎"32 "t"32 "s"32 "n"16 "d"8 "s"16 "(wdt)"32*5 "b"32 "⇁"32 "d"32 "h"8 "b"16 "d"16 |
  "(eo⇁)"8 "é"8 "(aoé)"16 "⥎"8 "t"32 "s"32 "(i⥔é’)"8 "t"8 "."32 "t"32 "g"32 "n"32 "r"8 |
  "e"8 "(hz)"8 "⥎"16 "t"32 "⥎"32 "z"16 "h"16 "i"8 "(hz)"8 "(bhc)"8. "’"16 |
  "(oh)"8 "a"8 "i"8. "o"16 "(?bh)"4. \skip 8 |
}

\score {
  \new PianoStaff <<
    \context Staff = "md" { \md }
    \new Lyrics { \parolesAutoA }
    \context Staff = "mg" { \clef bass \mg }
  >>
  \header { piece = "Allemande" }
  \layout { }

  \midi {
    \tempo 4 = 60
  }
}


global =  {
  \time 4/4 \key mi \minor
}

% Gigue
sop =  \relative do' {
  \global
  \voiceOne
  r8 mi sol fad16 mi si'4 mi,8 la
  sol4 fad sol re8. mi16
  re4 do8. re16 si4 la
  si la8. re16 r8 mi sol fad16 mi
  fad4 ~ fad8 re16 sol mi8 fad16 sol la8 ~ la32_([ sol fad mi])
  r8 si'8 re do16 si do4 si
  si4. la8 la si16 la sol8. fad32 sol fad2 si
  \bar ":..:"
  % Second part
  fad8 sol16 mi red4 mi8 fad16 re dod8 re16 mi
  red4 mi8 fa?16 re do2
  do8. si16 la4 si ~ si8. si16
  dod4. la'16 red, mi4 fad
  r8 si16 fad sol4 r8 la16 mi fad4
  r r8 sol16 si, dod8. re16 re8 mi16 dod
  \barNumberCheck #15
  <fad, la re>4 r8 re''16 la si2 % FIXME : chord accros the two staves (fad la on left and re on right)
  si4. la8 fad sol16 mi mi8. red16
  <sold, si mi>4 ~ <sold si mi>8. <la red>16 <si mi>2\fermata
  \bar ":|."
}

alt =  \relative do' {
  \global
  \voiceTwo
  s1
  s4 mi8. red16 mi4 si8. do16
  do8. si16 si8 la la sol sol8. fad16
  sol8 s s4 re' dod
  re8. \gomg \stemNeutral la16 \gomd \stemDown s2.
  re4 s r8 mi sol8. red16
  mi2 red4 mi
  red2 <red fad>
  % Second part
  s1
  s4 si si la
  la8 s s2.
  s1
  s4 r8 mi'16 si dod4 r8 re16 la
  si2 la4 s4
  s2 r4 r8 mi'16 si
  do4 ~ do8. dod16 si4 s
  s1
}

ten =  \relative do' {
  \global
  \voiceOne
  s1*4
  s4 si4 ~ si la ~
  la << si \\ sold >> la s
  r8 mi sol fad16 mi fad4 sol8 la
  si4 fad8. si16 ~ si2
  % Second part
  r4 \stemNeutral si8 do16 la sold4 la8. sol16
  \Up fad4 s4 r16 mi16_( fad sol) la8. mi16
  fad8. sol16 sol8. fad16 sol4 re8 sol
  \barNumberCheck #12
  la2 sol4 la8. fad16 ~
  <fad si>4 ~ si la s
  r8 re, sol4 sol8. fad16 << sol4 \\ mi >>
  re2 re4 mi
  mi4 ~ mi8. la16 la8. sol16 <fad la>4
  mi si8 mi16 fad sold2\fermata
}

bas =  \relative do' {
  \global
  \voiceTwo
  r2 r8 si do si16 la
  si8 mi,16 mi' s4 r8 mi, sol fad16 mi
  fad8 re16 sol mi8 fad sol8. si,16 do8 la16 re
  \stemUp sol,8 re'16 sol^~ \stemDown sol8 sol16 fad mi2
  re4~ re8 si do2
  si la4 si
  do2 si
  r8 si4. ~ si2
  % Second part
  s1
  si8 do16 la sold4 la2
  r8 re ~ re4 r8 sol,4.
  sol'4 fad sol8. mi16 ~ mi8. red16 ~
  red4 mi la, re
  sol,2 la
  r8 re,8 fad4 sol sold
  la2 red8. mi16 si4
  r8 mi,4. ~ mi2_\fermata
}

md =  { \simultaneous { \alt \sop } }
mg =  {
  \mergeDifferentlyDottedOn
  \simultaneous { \bas \ten }
}

% Généré automatiquement par lilypond/generer_paroles.py.
% Ne pas éditer à la main : modifier regles.txt puis relancer le script.
parolesAutoB = \lyricmode {
  \skip 8 "h"8 "z"8 "c"16 "h"16 "t"8 "b"8 "(àh)"8 "(b⥎)"16 "é"16 |
  "(bz)"8 "o"16 "h"16 "(hc)"8. "’"16 "(hz)"8 "o"8 "(.bd)"8 "⥔"16 "(o⇁h)"16 |
  "(⥔⇁d)"8 "u"16 "(.b)"16 "(ob⇁)"8 "(⥔é)"16 "d"16 "(.éb)"8 "."16 "i"16 "(a.é)"8 "e"16 "(u⥔)"16 |
  "(o.b)"8 "u"16 "."16 "é"8 "."16 "(⥔d)"16 "(od)"8 "h"8 "(↹z)"8 "c"16 "h"16 |
  "(udc)"8. "é"16 "b"8 "(id)"16 "z"16 "(ah)"8 "c"16 "z"16 "(é⥎)"32*5 "z"32 "c"32 "h"32 |
  "(id)"8 "t"8 "(?bn)"8 "s"16 "t"16 "(eés)"8 "h"8 "(izt)"8. "’"16 |
  "(aht)"8 "o"8 "."8 "(⥔⥎)"16 "o"16 "(i⥔’⥎)"8 "t"16 "⥎"16 "(.hz)"8 "é"16 "c"32 "z"32 |
  "(b’c)"8 "i"8 "⥔"8. "b"16 "(’ct)"2 |
  "c"8 "z"16 "h"16 "(b’)"8 "à"16 "é"16 "(?h)"8 "c"16 "d"16 "(é↹)"8 "d"16 "(.h)"16 |
  "(i⥔’)"8 "a"16 "e"16 "(wbh)"8 "6"16 "d"16 "(eb⇁)"16 "o"16 "⥔"16 "."16 "é"8. "o"16 |
  "(⥔é⇁)"8 "u"16 "(.b)"16 "(.é)"8. "⥔"16 "(.b)"8 "o"8 "u"8 "."16 "b"16 |
  "(.é↹)"4 "⥔"8 "⥎"16 "’"16 "(.h)"8. "o"16 "(éc)"8. "(,⥔)"16 |
  "b"8 "t"16 "c"16 "(oz)"8 "h"16 "b"16 "(eé↹)"8 "⥎"16 "h"16 "(uc)"8 "d"16 "é"16 |
  "(ob)"8 "u"8 "."8 "z"16 "b"16 "(e.é↹)"8. "(⥔d)"16 "(o.d)"8 "h"16 "↹"16 |
  "(u⥔éd)"8 "i"8 "u"8 "n"16 "⥎"16 "(out)"4 "(wo)"8 "h"16 "b"16 |
  "(eo⇁t)"4. "⥎"16 "(é↹)"16 "(,ébc)"8 "z"16 "(o.h)"16 "(i⥔éh)"8. "’"16 |
  "(o?bh)"8 "a"8 "i"8 "o"16 "(⥔é’)"16 "(?bh)"2 |
}

\score {
  \context PianoStaff <<
    \context Staff = "md" { \md }
    \new Lyrics { \parolesAutoB }
    \context Staff = "mg" { \clef bass \mg }
  >>
  \header { piece = "Gigue" }
  \layout { }

  \midi {
    \tempo 4 = 69
  }
}

% Courante
global =  {
  \time 6/4 \key mi \minor \partial 4
}

sop =  \relative do'' {
  \global
  \voiceOne
  r8 sol8
  sol4. la8[ sol fad] mi4 si'4. si8
  <sol si>2. mi'4 mi4. red8
  mi4 si4. re8 ~ re4 do4. si8
  la4. la8 si[ dod] re2 ~ re8 dod
  dod2 ~ dod16 dod si lad? si4 si4. lad8
  si2. si2
  \bar ":..:"
  % Second part
  r8 fad8
  fad4. fad8 sol4 la <sold si> <la do>
  do4. do8[ si la] si4 la2
  sol4. do8~ do[ si~] si si si4. la8
  si4. red8 mi2 do4. do8
  si2 sol fad
  mi2. mi2\fermata s4
  \bar ":|."
}

alt =  \relative do' {
  \global
  \voiceTwo
  s4
  <si mi>4 s2. red2 |
  mi2. sol4 la2
  s4 si ~ si mi,2 ~ mi8 sol
  fad2. fad4 sol2 ~
  sol4 fad2 ~ fad4 mi2
  s2. <red fad>2
  % Second part
  s4
  s2. \shiftOn \stemUp mi8 fad s2
  la2. \stemDown sol4 sol4. fad8
  sol4 ~ sol sol fad mi2
  red4. si'8 ~ si4. si8 si4 la
    <<
    {\shiftOn la2 s1}
    \\
    {red,4. red8 mi2 mi4. red8}
    >>
  s2. <sold, si>2 s4
}

ten =  \relative do {
  \global
  \voiceOne
  r4
  mi2. ~ mi4 fad2
  mi1 s2
  r4 r mi ~ mi la2 ~
  la4 la2 si mi4 ~
  mi16 mi re dod re2 ~ re4 dod2
  si fad4 si2
  % Second part
  r4
  si2  si4 \gomd \stemDown do re mi
  re \gomg \stemUp re,2 ~ re4 re2
  s1 s4 mi4
  fad2 mi ~ mi4 fad
  fad2 sol4. la8 si2
  mi,2 si4 mi2 s4
}

bas =  \relative do {
  \global
  \voiceTwo
  s4
  r mi,2 do'4 si2
  r4 mi,2. fad2
  sold2. la
  re2 dod4 si mi2
  fad1 fad2
  r4 si,2 ~ si
  % Second part
  s4
  r4 si4 mi8 re do4 si la8 si16 do
  fad,2. sol4 re2
  \stemNeutral mi4 mi'2 re4 \stemDown do2
  si sold la
  si1 ~ si2
  r4 mi,2 ~ mi_\fermata s4
}

md =  {
  % merge quarter head of quarter dotted and non-dotted
  % (more readable in this piece....)
  \mergeDifferentlyDottedOn
  \simultaneous { \alt \sop } }
mg =  { \simultaneous { \bas \ten } }

% Généré automatiquement par lilypond/generer_paroles.py.
% Ne pas éditer à la main : modifier regles.txt puis relancer le script.
parolesAutoC = \lyricmode {
  \skip 8 "z"8 |
  "(obhz)"4 "a"8 "⥎"8 "z"8 "c"8 "(ah)"4 "(i⥔’t)"4. "t"8 |
  "(ohzt)"4 "a"2 "(zr)"4 "(u⥎r)"4. "f"8 |
  "(wr)"4 "t"4 "o"8 "n"8 "(eh)"4 "(és)"4. "(zt)"8 |
  "(uc⥎)"4 "é"8 "⥎"8 "(jt)"8 "g"8 "(ibcn)"4 "(oz)"4 "h"8 "g"8 |
  "(⥔g)"16 "h"16 "d"16 "↹"16 "(dc)"16*5 "g"16 "t"16 "⥤"16 "t"4 "(⥔↹ht)"4. "⥤"8 |
  "(bt)"4 "i"4 "⥔"4 "(b’ct)"2 \skip 8 "c"8 |
  "(bc)"4 "i"8 "c"8 "(obz)"8 "u"8 "(a⇁h⥎)"8 "c"8 "(idƒt)"4 "(eh⥎s)"8 "i"16 "a"16 |
  "(ud⥎s)"4 "u"8 "s"8 "t"8 "⥎"8 "(ozt)"4 "(iuz⥎)"4. "c"8 |
  "(az)"4 "o"8 "s"8 "z"8 "t"8 "(uc)"8 "t"8 "(aht)"4 "o"8 "⥎"8 |
  "(i⥔’t)"4. "(tf)"8 "(wor)"4. "t"8 "(ets)"4 "(⥔⥎)"8 "s"8 |
  "(i⥔’⥎t)"4. "’"8 "(.hz)"4. "é"8 "(bhc)"4. "’"8 |
  "(oh)"4 "a"4 "i"4 "(o?bh)"2 \skip 4 |
}

\score {
  \new PianoStaff <<
    \context Staff = "md" { \md }
    \new Lyrics { \parolesAutoC }
    \context Staff = "mg" { \clef bass \mg }
  >>
  \header { piece = "Courante" }
  \layout { }

  \midi {
    \tempo 4 = 80
  }
}

% Sarabande

global =  {
  \time 6/4 \key mi \minor
}

sop =  \relative do'' {
  \global
  \voiceOne
  <si mi>4 ~ mi16_( mi re do) si2. dod4
  re4. re8 re2. mi8 re
  do4. do8 do2. si4
  << { si1. } \\ { s2 sol1 } >>
  fa'4\rest la,4 ~ la la si2 ~
  si1 s2
  fad2 mi'2. fad4
  <fad, si red>1.
  \bar ":..:"
  % Second part
  r4 fad' fad2. fad4
  sol fad mi2. mi4
  fad2 lad,2. lad4
  si2. la8 sol fad4 la
  sold2. sold4 la2
  do4 re8 mi si1
  la2 do2. do4
    <<
    { do2 si2. re4 re2 do2. } \\
    { \stemUp \shiftOn la2 la sol si si2. }
    >>
    <la do>4
  <sol si>2 <mi sol la>1
  <fad la>2 sol1~ | sol4 sol fad2. fad4 |
  fad8_( mi4.) mi2. red4
  mi1 r4 re'
    << { re2 do 2. } \\ { \stemUp \shiftOn si2 si2. } >> <la do>4
  <sol si>2 <mi sol la>1
  <fad la>2  sol1~ | sol4 sol fad2. fad4
  fad8_( mi4.) mi2. red4
  <sold, si mi>1.\fermata
  \bar ":|."
}

alt =  \relative do'' {
  \global
  \voiceTwo
  sol2 ~ sol sol
  s2 si1
  mi,2 re1 ~
  re4 re s1
  mi2\rest fad ~ fad4 fad
  \stemUp \shiftOn sol2. sol4 ~ <sol do>2 ~
  do4 si ~ \stemDown \shiftOff si4 si la2
  s1.
  % Second part
  s2 <si red>1
  s2 dod,1
  re2 dod1
  s1.
  s4 mi ~ <mi do'>1
  la2 la2. sold4
  la2 <mi la>1
  re2 re1
  mi2 mi2. mi4
  r red s1
  si2 <si mi~>1
  <mi do>2 do1
  si2 s1
  \gomg <sold si>1 s2 \gomd
  mi'2 mi2. mi4
  r red s1
  si2 <si mi~>1
  <mi do>2 do1 si2 s1
  s1.
}

ten =  \relative do {
  \global
  \voiceOne
  mi1.
  fad2 sol1
  sol2 fad1
  sol2 s1
  s1.
  r4 \gomd \stemDown si4 mi1
  fad2 \gomg \stemUp r mi,
  s1.
  % Second part
  r2 si'1 ~
  si2 la1
  s1.
    <<
    { r4 fad4 si1 ~
    \once\shiftOn si4 s s1
    s2 }
    \\
    { \stemUp s1.
    mi,1. ~
    mi2 }
    >>
  mi1 ~
  mi4 mi la1
  re,1.
  \stemNeutral sold,2 la1
  si2 dod2. dod4
  red2 mi ~
  \stemUp mi8_([ re do si)]
  s2 la'1
  sol2 <fad la>1
  mi1.
  mi
  \stemNeutral si2 dod2. dod4
  red2 mi ~
  \stemUp mi8_([ re do si)]
  s2 la'1
  sol2 <fad la>1
  mi1.
}

bas =  \relative do {
  \global
  \voiceTwo
  mi,1. si' la2 re1
  sol,2 ~ \stemNeutral sol4 la si dod
  re1 red2
  mi1 ~ \stemDown mi4 mi
  re2 do1
  <si fad' si>1.
  % Second part
  si
  mi2 s1
  re4 mi fad1
  red1.
  s
  mi, la fad2 sol1
  s1.*2
  s1 mi2
  la1. si
  r2 mi, sold ~
  sold la1
  s1.
  s1 mi2
  la1. si
  r2 mi,1_\fermata
}

md =  { \simultaneous { \alt \sop } }
mg =  { \simultaneous { \bas \ten } }

% Généré automatiquement par lilypond/generer_paroles.py.
% Ne pas éditer à la main : modifier regles.txt puis relancer le script.
parolesAutoD = \lyricmode {
  "(aoztr)"16*5 "r"16 "n"16 "s"16 "t"2 "z"4 "g"4 |
  "(i⥔n)"4. "n"8 "(.tn)"2. "r"8 "n"8 |
  "(e.hs)"4. "s"8 "(u⥔ds)"2. "t"4 |
  "(o.dt)"4 "d"4 "z"4 "e"4 "i"4 "j"4 |
  "u"4 "⥎"4 "c"4 "⥎"4 "(,t)"4 "c"4 |
  "(oz)"4 "b"4 "h"4 "z"4 "s"4 "o"4 |
  "(uc)"4 "t"4 "(ar)"4 "t"4 "(o⥎)"4 "⥙"4 |
  "(i⥔bctf)"1. |
  "i"4 "⥙"4 "(btf⥙)"2. "⥙"4 |
  "(ov)"4 "⥙"4 "(é↹r)"2. "r"4 |
  "(ud⥙)"4 "o"4 "(⥔↹⥤)"2. "⥤"4 |
  "(,t)"4 "⥔"4 "b"4 "⥎"8 "z"8 "c"4 "⥎"4 |
  "(oƒ)"4 "h"4 "s"4 "ƒ"4 "⥎"2 |
  "(a⥎s)"4 "n"8 "r"8 "(o⥎t)"2. "ƒ"4 |
  "(e⥎)"4 "o"4 "(éh⥎s)"2. "s"4 |
  "(uud⥎s)"2 "(od⥎t)"2 "z"4 "n"4 |
  "(whtn)"2 "(ehts)"2. "(h⥎s)"4 |
  "(izt)"4 "’"4 "(jhz⥎)"2. "j"4 |
  "(,bc⥎)"2 "(obhz)"2 "a"8 "u"8 "a"8 "i"8 |
  "(e⇁)"4 "z"4 "(é⇁c)"2. "c"4 |
  "(i.bc)"8 "h"4. "(⥔éh)"2. "’"4 |
  "(o?bh)"2 "a"2 "w"4 "n"4 |
  "(wohtn)"2 "(ehts)"2. "(h⥎s)"4 |
  "(izt)"4 "’"4 "(jhz⥎)"2. "j"4 |
  "(,bc⥎)"2 "(obhz)"2 "a"8 "u"8 "a"8 "i"8 |
  "(e⇁)"4 "z"4 "(é⇁c)"2. "c"4 |
  "(i.bc)"8 "h"4. "(⥔éh)"2. "’"4 |
  "(o?bh)"2 "a"1 |
}

\score {
  \new PianoStaff <<
  \context Staff = "md" { \md }
  \new Lyrics { \parolesAutoD }
  \context Staff = "mg" { \clef bass \mg }
  >>
  \header { piece = "Sarabande" }
  \layout { }

  \midi {
    \tempo 4 = 88
    }
}