% Each record defines a citation macro. LaTeX controls the lists and their order.
ENTRY { author title year month day journal booktitle howpublished cvdetails note
        cvadvised cvstars cvprefix volume number pages publisher school } {} {}
INTEGERS { pos total }
STRINGS { name }
FUNCTION {not} { { #0 } { #1 } if$ }
FUNCTION {if.present} { duplicate$ empty$ { pop$ "" } 'skip$ if$ }
FUNCTION {comma.field} { duplicate$ empty$ 'pop$ { ", " write$ write$ } if$ }
FUNCTION {authors}
{ #1 'pos := author num.names$ 'total :=
  { pos total > not }
  { pos #1 > { ", " write$ } 'skip$ if$
    author pos "{f. }{vv }{ll}{, jj}" format.name$ 'name :=
    "\cvname{" write$ name write$ "}" write$
    cvadvised empty$ 'skip$
      { "\cvmark{" write$ pos int.to.str$ write$ "}{" write$
        cvadvised write$ "}{\cvdag}" write$ } if$
    cvstars empty$ 'skip$
      { "\cvmark{" write$ pos int.to.str$ write$ "}{" write$
        cvstars write$ "}{*}" write$ } if$
    pos #1 + 'pos :=
  } while$
}
FUNCTION {render}
{ "\cvrecord{" write$ cite$ write$ "}{" write$ newline$
  authors ", \textquotedblleft{}" write$ title write$ "\textquotedblright{}" write$
  cvprefix comma.field
  journal empty$
    { booktitle empty$ { howpublished empty$ { school if.present } { howpublished } if$ } { booktitle } if$ }
    { journal } if$
  duplicate$ empty$ 'pop$ { ", \emph{" write$ write$ "}" write$ } if$
  publisher comma.field
  volume empty$ 'skip$ { ", vol.~" write$ volume write$ } if$
  number empty$ 'skip$ { ", no.~" write$ number write$ } if$
  pages empty$ 'skip$ { ", pp.~" write$ pages write$ } if$
  cvdetails comma.field
  ", " write$ month empty$ 'skip$ { month write$ day empty$ { " " } { " " write$ day write$ ", " } if$ write$ } if$ year write$
  note empty$ 'skip$ { " " write$ note write$ } if$ "." write$ "}" write$ newline$
}
FUNCTION {article} { render }
FUNCTION {book} { render }
FUNCTION {inbook} { render }
FUNCTION {incollection} { render }
FUNCTION {inproceedings} { render }
FUNCTION {misc} { render }
FUNCTION {phdthesis} { render }
FUNCTION {mastersthesis} { render }
FUNCTION {techreport} { render }
READ
ITERATE {render}
