\version "2.26.0"
% automatically converted by musicxml2ly from D:/User/a-sad-paven-for-these-distracted-tymes-mb-53-thomas-tomkins.mxl
\pointAndClickOff

%% additional definitions required by the score:
\language "italiano"

D = \tweak Stem.direction #DOWN \etc
U = \tweak Stem.direction #UP \etc


\header {
  title = "A Sad Pavan for These Distracted Times"
  copyright = "Set by Norbert Voßiek"
  composer = "Thomas Tomkins,  14/02/1649"
  "id: software" = "MuseScore 4.0.2"
  "id: encoding-date" = "2023-07-06"
}
\layout {
  \context {
    \Staff
    printKeyCancellation = ##f
  }
  \context {
    \Score
    doubleRepeatBarType = ":|.|:"
    autoBeaming = ##f
  }
}
PartPOneVoiceOne = {
  \repeat volta 2 {
    \clef "treble" \time 8/4 \key fa \major \tweak direction #UP \tempo \markup
    \normal-text \concat {
      \normal-text \smaller {
        \fontsize #-2 \rhythm { 4 }
        \char ##x2009 = \char ##x2009 60
      }
    } \oneVoice r2 \D do''2 \D si'2
    \voiceOne \U do''4 \U re''4 ~ | % 1
    \U re''8 [ \U do''8 ] \U do''4 ~ \U do''4 \U sib'4 \U la'2 \U si'2 \break | % 2
    \U re'4 \U mib'2 \U re'4. ^\prall \oneVoice \U mi'8 ^\mordent \U fad'4
    \voiceOne \U re''2 | % 3
    \U dod''4 \U re''2 \U mi''4. \U re''8 \U re''2 \U dod''4 \break | % 4
    \U re''8 [ \U la'8 ] \U sib'2 \U la'4 \U sib'4 \U do''4. \U sib'8 \U sib'4 ~
    | % 5
    \U sib'4 \U la'4 \U sib'4 \U sol'4 ~ r4 r8 \U re''4 \U mi''16 [ \U fa''16 ]
    \U mib''4 \break | % 6
    \U re''2 \U re''4. \U do''8 ^\mordent si'1
  }
  \repeat volta 2 {
    | % 7
    r4 \U sol'2 ^\prall \U la'4 ^\prall \U sib'2. \U do''4 ^\prall \break | % 8
    \U re''2. \U do''4 ^\prall \U sib'4 \U la'4. \U sol'8 [ \oneVoice \U fad'8
    ^\prall \U mi'8 ] | % 9

    \barNumberCheck #10
    \voiceOne \U fad'4 ^\prall \U fa''2 \U mi''4 \oneVoice \D re''2. \D do''4
    ^\prall \break | % 10
    \D sib'2. \U la'4 ^\prall \voiceOne \U sol''2. \U fa''4 ^\prall | % 11
    \U mib''4 \U re''4 \U do''4 \U mib''4 \U re''2 r2 \pageBreak | % 12
    \oneVoice \D do''8. [ \D re''16 ] \D sib'4 \U la'4 \U sol'4 \U la'4
    \voiceOne \U sib'4 \U do''8. [ \U re''16 ] \U sib'4 | % 13
    \U re''8. [ \U mi''16 ] \U dod''4 \oneVoice <fad' la' re''>1.
  }
  \break \repeat volta 2 {
    | % 14
    \voiceOne \U sib'2 ^\mordent \U do''2 ^\mordent \U re''4. \U do''8 [ \U sib'8
    \U la'8 ] \U sol'4 | % 15
    \U do''4 \U mib''4 \U re''2 \U do''4. \U sib'!16 [ \U la'16 \U sol'8 \U fa'8
    ] \U do''4 ~ \break | % 16
    \U do''4 \U re''2 ^\prall \U mi''4. ^\prall \oneVoice \U re''8 [ \U do''8
    ^\prall \U sib'8 \U la'8 \U si'16 \U do''16 ] \voiceOne \U re''4 ~ | % 17
    \oneVoice \U re''8 [ \U dod''16 \U si'16 ] \D dod''4 \voiceOne \U fa''2 \U
    sol''2 \U la''8. [ \U sol''16 \U fa''8 \U mi''8 ] \break | % 18
    \U re''8 [ \U mi''16 \U fa''16 ] \U sol''2 \U fad''8 ^\prall [ \U mi''8 \U
    fad''8 ] \U sol''4 \U fad''8 [ \U sol''8. \U fa''16 \U mi''8. \U re''16 ] | % 19

    \barNumberCheck #20
    \U do''8. [ \U sib'16 \U la'8. \U sol'16 \U fa'8. \U mib'16 ] \U sib'4 \U
    do''2 \U re''2 \break | % 20
    \U re''2 \U mib''2 \U fa''4. \U mib''8 \U re''4. \U do''16 [ \U sib'16 ] | % 21
    \U la'2 \U si'4 \U do''4 \U re''2 \U mib''4. \U re''8 \break | % 22
    \U do''8 [ \U re''8 ] \U mib''4 \U re''2 re''1
  }
}

PartPOneVoiceTwo = {
  \repeat volta 2 {
    \clef "treble" \time 8/4 \key fa \major s1. \D sol'2 | % 1
    \D fad'8 [ \D sol'8 ] \D la'4 ~ ^\mordent \D la'8 [ \D sol'8 ] \D sol'2 \D
    fad'4 \D <re' sol'>4. \D fa'16 [ \D mi'16 ] \break | % 2
    r1 s2 \D sol'2 | % 3
    \D la'2 \D sol'2. \D fa'4 \D mi'4. \D sol'8 ^\prall \break | % 4
    \D fad'4 r8 \D fa'8 \D sol'4 \D fa'2 \D sol'4 \D fa'2 | % 5
    \D fa'4. \D mib'8 \D re'2 \D sol'4 \D fad'4 \D sol'4 \D la'4 ~ \break | % 6
    \D la'8 [ \D sol'8 ] \D sol'2 \D fad'4 <re' sol'>1
  }
  \repeat volta 2 {
    | % 7
    \D mib'2 r8 \D mib'8 \D fa'4 \D sol'2 \D fa'2 ~ \break | % 8
    \D fa'2 \D re'2. \D do'4. r8 s4 | % 9

    \barNumberCheck #10
    r4 r4 \D fa'!2 s1 \break s1 \D sol'2 \D do''2 ~ | % 11
    \D do''4 \D sib'4 \D la'4 ^\prall \D sol'4 \D fad'4 \D sol'4 \D la'4 \D sib'4
    \pageBreak s4*5 \D sol'4 \D la'4 \D sol'4 | % 13
    \D fa'?4 \D mi'4 s1.
  }
  \break \repeat volta 2 {
    | % 14
    sol'4\rest \D sol'2 \D la'2 \D sib'8 [ \D la'8 ] sol'4\rest \D sol'4 ~ | % 15
    \D sol'4. \D do''8 [ \D do''8 \D si'16 \D la'16 ] \D si'4 ^\mordent \D sol'4
    r2 \D sol'4 \break | % 16
    \D la'2 \D sib'2 s1. \D re''8. [ \D dod''16 \D si'8 \D la'8 \D sol'8 ] \D
    fa'4 \D mi'8 ^\mordent r8 \D do''8 [ \D re''8. \D do''16 ] \break | % 18
    \D sib'8. [ \D la'16 ] \D sol'4 \D la'2 \D la'4 \D si'2 ^\mordent \D do''8.
    [ \D sib'16 ] | % 19

    \barNumberCheck #20
    \D la'8. [ \D sol'16 ] \D fa'4 r4 \D re'4 \D do'4 \D fa'4 r4 \D fa'4 ~
    ^\mordent \break | % 20
    \D fa'4 \D sol'2 ^\mordent \D la'8 ^\mordent [ \D sib'16 \D do''16 ] \D sib'4
    \D la'4. \D sol'8 \D sol'4 ~ | % 21
    \D sol'8 [ \D fad'16 \D sol'16 ] \D fad'4 ^\mordent \D re'4 \D mib'4 \D fa'4
    \D sol'4. \D fa'8 \D mib'4 \break | % 22
    \D sol'2 \D sol'4 \D re'4 <re' sol'>1
  }
}

PartPOneVoiceThree = {
  \repeat volta 2 {
    \clef "treble" \time 8/4 \key fa \major s1*4 \break s1*4 \break s1*4 \break
    s1*2
  }
  \repeat volta 2 {
    s1*2 \break s1*4 \break s1*4 \pageBreak s1*4
  }
  \break \repeat volta 2 {
    s1*4 \break s1*4 \break s1*4 \break s2*5 \U sol'2 s1 \break s1*2
  }
}

PartPOneVoiceFive = {
  \repeat volta 2 {
    \clef "bass" \time 8/4 \key fa \major <mib sol>1 \U sol2 \U mib4 \U re4 ~ | % 1
    \U re4 \U mi4 \U fad4 ^\prall \U sol4 \U <la re'>2 \U sol2 \break | % 2
    \U sib2 \U la2 \U si4 \U do'4 \U sib2 | % 3
    \U la2 \U si2 \U dod'4 \U re'4 \U la2 \break | % 4
    \U la4 \U re'4 \U do'4. \U do'8 \U re'4 \U mib'2 \U <sib re'>4 | % 5
    \U do'2 r4 \U sib2 \U la4 \U si4 \U do'4 ~ \break | % 6
    \U do'4 \U sib4 r4 \U re'4 sol1
  }
  \repeat volta 2 {
    | % 7
    \U sib2 \U sol2. \U la4 ^\prall \U sib2 ~ \break | % 8
    \U sib4 \U do'4 ^\prall \U re2 \U re8 [ \U mi8 \U fa8 \U mi8 ] \U re4 \U sib4
    | % 9

    \barNumberCheck #10
    \U la2 \U do2 r8 \U fa'8 \U mi'4 ^\prall \U re'2 ~ \break | % 10
    \U re'4 \U do'4 ^\prall \U sib2. \U la4 \U sol2 | % 11
    \U do'2. \U sib4 r8 \U do'8 \U <sol sib>4 \U <fad la>4 \U sol4 \pageBreak | % 12
    \U <fad la>4 \U <sol sib>4 \U do'8. [ \U re'16 ] \U <sol sib>4 \U do'8. [ \U
    re'16 ] \U sib4 ^\prall \U fad4 \U sol4 | % 13
    \U la2 <la re'>1.
  }
  \break \repeat volta 2 {
    | % 14
    \oneVoice r4 \U mib'2 \U fa'2 \U sol'4. \U fa'8 [ \U mib'8 \U re'8 ] | % 15
    \U mib'8 [ \U re'8 ] \U do'4 \U fa'4 \U sol'4 \U mi'8 [ \U do'8 ] \voiceOne
    \U fa'2 \U mi'4 ^\prall \break | % 16
    \clef "bass" \U fa'4. \U mi'8 [ \U re'8 \U mi'16 \U fa'16 ] \U sol'4 \U fa'4
    \U mi'4. \U re'8 \change Staff="1" \D fa'4 \change Staff="2" | % 17
    \U mi'2 ^\prall \U re'8 [ \U la8 \U re'8. \U do'16 \U re'8 \U do'8 \U <sib
    re'>8 \U do'8 \U fa'8. \U mi'16 ] \U re'4 ~ \break | % 18
    \U re'8 [ \U do'8 ] \U re'4 \U mi'4 \U re'4. \U do'8 [ \U si8 \U la8 ] \U
    sol4 \U do'4 ~ | % 19

    \barNumberCheck #20
    \U do'8 [ \U la16 \U sib16 ] \U do'4. \U sib8 r8 \U sib4 \U la16 [ \U sol16
    ] \U la4 \U sib2 \break | % 20
    \U sib4. \U la8 ^\mordent [ \U sol8 \U la16 \U sib16 ] \U do'4 \U fa8 \U re'4
    \U do'8 \U sib4. ^\prall \U la16 [ \U sol16 ] | % 21
    \U re'4 \U sol2 r4 \U sol2 \U do'4. \U si8 \break | % 22
    \U do'2. \U si8 ^\prall [ \U la8 ] <sol si>1
  }
}

PartPOneVoiceSix = {
  \repeat volta 2 {
    \clef "bass" \time 8/4 \key fa \major do1 \D <sol, re>2 \D do4 \D si,4 ~ | % 1
    \D si,4 \D do4 re1 \D <sol, re>2 \break | % 2
    \D sol2 \D fad?2 \D sol4 \D la4. \D sol8 \D sol4 ~ | % 3
    \D sol4 \D fad4 \D sol4. \D mi8 \D la2 \D <la, mi>2 \break | % 4
    \D re4. \D re8 \D mib4 \D fa4. \D mib8 \D <mib sol>4 \D fa2 ~ | % 5
    \D fa2 \D sib,4. \D do8 \D re2. \D do4 \break | % 6
    \D re2 \D <re la>2 <sol, re>1
  }
  \repeat volta 2 {
    | % 7
    mib1 \D mib2 \D re2 \break | % 8
    \D sib,2 \D fad,2 \D sol,4 \D la,4 \D sib,4. \D do8 | % 9

    \barNumberCheck #10
    \D re4. \D do16 ^\prall [ \D sib,16 ] \D la,2 \D sib2. \D la4 \break | % 10
    \D sol2. \D fa4 \D mib2. \D re4 | % 11
    do1 \D re2 \D re4 \D mi4 \pageBreak | % 12
    re1 \D re2 \D re2 ~ | % 13
    \D re4 \D la,4 re1.
  }
  \break \repeat volta 2 {
    s4*13 r4 \D do'2 \break | % 16
    \clef "bass" \D fa2 \D sol2 \D la4. \D sol8 [ \D fa8. \D mi16 ] \oneVoice \D
    re4 | % 17
    \voiceTwo \D la2 \D re2 \D sib8 [ \D la8 \D sol8 \D do'8 ] \D fa2 \break | % 18
    \D sol4 \D sib4 \D do'4 \D re'4 \D re2 \D mi2 | % 19

    \barNumberCheck #20
    \D fa4. \D mib8 [ \D re8. \D do16 ] \D sib,4 \D fa2 \D <sib, fa>2 \break | % 20
    \D sib,2 \D do2 \D re2 \D re2 ~ | % 21
    \D re4 \D re4 \D sol,4 \D do2 \D si,4 \D do4. \D re8 \break | % 22
    \D mib4 \D do4 \D sol2 <sol, re>1
  }
}

PartPOneVoiceSeven = {
  \repeat volta 2 {
    \clef "bass" \time 8/4 \key fa \major s1*4 \break s1*4 \break s1. \U la4
    s4*9 \break s1*2
  }
  \repeat volta 2 {
    s1*2 \break s1*4 \break s1*4 \pageBreak s2 \D fad4 s4 \D <fad la>4 \D sol4
    s2*5
  }
  \break \repeat volta 2 {
    s1*4 \break | % 16
    \clef "bass" s1*4 \break s1*4 \break s1*4 \break s1*2
  }
}


% The score definition
% Généré automatiquement par lilypond/generer_paroles.py.
% Ne pas éditer à la main : modifier regles.txt puis relancer le script.
parolesAuto = \lyricmode {
  "(aj.)"2 "s"2 "(ou.7)"2 "(ajzs)"4 "(4un)"4 |
  "6"8 "(zs)"8 "(ao⥙s)"4 \markup \concat { "(" "u" "." \lower #0.4 \fontsize #-3 "5.5" ")" }8 "z"8 "(.zt)"4 "(éd⥙)"4 "6"4 "(ou.dz7)"4. "c"16 "h"16 |
  "(.bd)"4 "’"4 "(5é)"4 \markup \concat { "’" \lower #0.4 \fontsize #-3 "d’d" }4 "(.⥤)"8 "h"8 "(é⥎6)"4 "(bzn)"8 "."8 "."4 |
  "(é⥙f)"4 "(5n)"4 "(.⥤z)"4 "r"8 "o"8 "(é⇁)"8 "n"8 "(dcn)"4 "(⥔oéh)"4 "f"8 \markup \concat { "⥙" \lower #0.4 \fontsize #-3 "z⥙z" }8 |
  "(ué6n)"8 "⥙"8 "(dt)"8 "(uc)"8 "(j⥎z)"4 "(⥣c⥙)"8 "⥎"8 "(dt)"8 "j"8 "(j.’zs)"4 "(⥣éc)"8 "t"8 "(bdt)"4 |
  "(⥎c)"4 "⥙"8 "’"8 "(idt)"4 "(bz)"8 "a"8 "(uz)"4 "(é6)"8 "n"8 "(⥤z)"8 "r"16 "⥥"16 "(a⥎⥙g)"4 |
  "(un)"8 "z"8 "(bz)"4 "(uén)"4 "(d6)"8 "s"8 "(ou.dz7)"1 |
  "(jb’)"4 \markup \concat { "⥙" \lower #0.4 \fontsize #-3 "z⥙z" }4 "."8 "’"8 \markup \concat { "(" "c" "t" \lower #0.4 \fontsize #-3 "⥙t⥙" ")" }4 "(jzt)"4 \markup \concat { "b" \lower #0.4 \fontsize #-3 "ébé" }4 "(ubc)"4 \markup \concat { "n" \lower #0.4 \fontsize #-3 "sns" }4 |
  "(in)"4 \markup \concat { "d" \lower #0.4 \fontsize #-3 "⥎d⥎" }4 "(3ud)"4 \markup \concat { "n" \lower #0.4 \fontsize #-3 "sns" }4 "(out)"8 "o"8 "(⥔⥣⥎⥙)"8 "o"8 "(iu)"8 "z"8 \markup \concat { "(" "b" "z" \lower #0.4 \fontsize #-3 "6z6" ")" }8 "(ah)"8 |
  \markup \concat { "(" "u" "é" "z" \lower #0.4 \fontsize #-3 "6z6" ")" }4 "⥥"8 \markup \concat { "u" \lower #0.4 \fontsize #-3 "aua" }16 "i"16 "(⥔ac)"4 "r"4 "(bn)"8 "c"8 \markup \concat { "c" \lower #0.4 \fontsize #-3 "hch" }4 "d"4 \markup \concat { "(" "é" "n" \lower #0.4 \fontsize #-3 "sns" ")" }4 |
  "(.t)"4 \markup \concat { "d" \lower #0.4 \fontsize #-3 "⥎d⥎" }4 "b"4 \markup \concat { "(" "⥣" "t" \lower #0.4 \fontsize #-3 "⥙t⥙" ")" }4 "(jzv)"4 "é"4 "(.s)"4 \markup \concat { "(" "u" "v" \lower #0.4 \fontsize #-3 "⥥v⥥" ")" }4 |
  "(a⥎g)"4 "(tn)"4 \markup \concat { "(" "t" \lower #0.4 \fontsize #-3 "⥙t⥙" "s" ")" }4 "(bzg)"4 "(u6n)"8 "⥎"8 "(.bz)"4 "(u5é⥙)"4 "(o.t)"4 |
  "(u5és)"8. "n"16 "(.bt)"4 "(5⥎⥙)"8. "d"16 "(.bz)"4 "(u5é⥎⥙)"8. "d"16 \markup \concat { "(" "." "⥎" \lower #0.4 \fontsize #-3 "b⥎b" "z" "t" ")" }4 "(u5⥙s)"8. "n"16 "(.zt)"4 |
  "(écn)"8. "r"16 "(⥔hf)"4 "(uéd6⥙n)"1. |
  "t"4 "(’z)"4 "s"4 "(c⥙)"4 "n"4 "(zt)"8 "(⥙s)"8 "t"8 "(c⥙)"8 "(’z)"8 "d"8 |
  "(’s)"8 "d"8 "(⥎g)"8 "s"8 "(csn)"8 "7"16 "⥙"16 "(z7)"4 "(hzs)"8 "⥎"8 "c"8 "t"16 "⥙"16 "(⥎z)"8 "c"8 \markup \concat { "(" "c" \lower #0.4 \fontsize #-3 "hch" "z" "s" ")" }4 |
  "(⥣c⥙)"4 \markup \concat { "r" \lower #0.4 \fontsize #-3 "nrn" }8 "h"8 "(.dt)"8 "h"16 "c"16 \markup \concat { "(" "z" "⥥" \lower #0.4 \fontsize #-3 "r⥥r" ")" }4 "(éc)"8 "n"8 \markup \concat { "(" "h" "n" \lower #0.4 \fontsize #-3 "sns" ")" }8 "(.t)"8 "(⥣⥙)"8 "(d7)"16 "(os)"16 "(ucn)"4 |
  \markup \concat { "(" "é" "c" \lower #0.4 \fontsize #-3 "hch" ")" }8 "f"16 "7"16 "f"4 "(udn⥥)"8 "é"16 "f"16 "(d7)"8 "⥙"16 "⥎"16 "(bdzv)"8 "(é⥎c)"8 "(.bd)"8 "(⥎h)"8 "(⥣cl)"8 "s"16 "(hv)"16 "(dn⥥)"8 "r"16 "s"16 |
  "(.tn)"8 "(⥎r)"16 "(⥙⥥)"16 "(bdzv)"4 "(⥎h⥙)"4 \markup \concat { "(" "d" "v" \lower #0.4 \fontsize #-3 "8v8" ")" }8 "r"8 "(u⥙8)"8 "(⥎v)"8 "(⥤7)"8 "(é8)"8 "(o.v)"8. "⥥"16 "(⥎sr)"8. "(tn)"16 |
  "(⥣⥙s)"8 "é"16 "(bzt)"16 "(⥎c⥙)"8 "j"16 "z"16 "(uc)"8 "b"16 "(a’)"16 "(idt)"8 "b"8 "(⥣⥎s)"8 "é"16 "."16 "(éc)"4 "(i⥣bn)"4 "c"4 |
  "(ibn)"4 "z"8 "é"8 "(a.g)"8 "é"16 "b"16 "(⥎⥙)"8 "t"16 "s"16 "(u⥣t⥥)"8 "d"8 "⥙"8 "(⥎g)"8 \markup \concat { "(" "u" "⥎" \lower #0.4 \fontsize #-3 "b⥎b" "n" ")" }8 "z"8 "z"8 "(és)"16 "(.t)"16 |
  "(d⥙)"8 "6"16 "z"16 "(u.6)"4 "(odz7)"4 "(a’s)"4 "(.cn)"4 "(4z)"4 "(a⥎g)"8 "c"8 "’"8 "(u⥤n)"8 |
  "(j⥎zs)"8 "n"8 "(ag)"4 "(.zn)"4 \markup \concat { "(" "⥎" \lower #0.4 \fontsize #-3 "⥤⥎⥤" "d" ")" }8 "é"8 "(ou.⥤dzn)"1 |
}

\score {
  <<
    \new PianoStaff <<
      \set PianoStaff.instrumentName = "Cembalo"
      \set PianoStaff.shortInstrumentName = "Cbl."
      \context Staff = "1" <<
        \mergeDifferentlyDottedOn
        \mergeDifferentlyHeadedOn
        \context Voice = "PartPOneVoiceOne" {
          \voiceOne \PartPOneVoiceOne
        }
        \context Voice = "PartPOneVoiceTwo" {
          \voiceTwo \PartPOneVoiceTwo
        }
        \context Voice = "PartPOneVoiceThree" {
          \voiceThree \PartPOneVoiceThree
        }
      >>
      \new Lyrics { \parolesAuto }
      \context Staff = "2" <<
        \override Staff.BarLine.allow-span-bar = ##f
        \mergeDifferentlyDottedOn
        \mergeDifferentlyHeadedOn
        \context Voice = "PartPOneVoiceFive" {
          \voiceOne \PartPOneVoiceFive
        }
        \context Voice = "PartPOneVoiceSix" {
          \voiceTwo \PartPOneVoiceSix
        }
        \context Voice = "PartPOneVoiceSeven" {
          \voiceThree \PartPOneVoiceSeven
        }
      >>
    >>
  >>
  \layout {}
  % To create MIDI output, uncomment the following line:
  % \midi { \tempo 4 = 60 }
}

