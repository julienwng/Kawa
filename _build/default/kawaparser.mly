%{

  open Lexing
  open Kawa

%}

%token <int> INT
%token TRUE FALSE
%token OPP NOT
%token PLUS MINUS STAR DIV REM INF INFEQ SUP SUPEQ DIFF AND OR
%token ASSIGN
%token <string> IDENT
%token MAIN
%token LPAR RPAR BEGIN END SEMI
%token PRINT EQ IF ELSE
%token EOF


%left PLUS MINUS
%left STAR DIV REM
%left LPAR RPAR


%start program
%type <Kawa.program> program

%%

program:
| MAIN BEGIN main=list(instruction) END EOF
    { {classes=[]; globals=[]; main} }
;

instruction:
| PRINT LPAR e=expression RPAR SEMI { Print(e) }
| x=IDENT EQ e=expression SEMI {Set(Var x, e)}
| IF LPAR e=expression RPAR BEGIN s1=list(instruction) END ELSE BEGIN s2=list(instruction) END
          {If(e, s1, s2)}
;

%inline unop:
| OPP {Opp}
| NOT {Not}
;

%inline binop :
| PLUS {Add}
| MINUS {Sub}
| STAR {Mul}
| DIV {Div}
| REM {Rem}
| INF {Lt}
;

%inline comp :
| INF {Lt}
| INFEQ {Le}
| SUP {Gt}
| SUPEQ {Ge}
| EQ {Eq}
| DIFF {Neq}
;

%inline andor : 
| AND {And}
| OR {Or}
;

expression:
| n=INT { Int(n) }
| TRUE {Bool(true)}
| FALSE {Bool(false)}

| x=IDENT { Get(Var x) }

(* Unop *)
| op=unop e=expression {Unop(op, e)}

(* Binop *)
| e1=expression op=binop e2=expression {Binop(op, e1, e2)} 
| LPAR e1 = expression op=binop e2=expression RPAR {Binop(op, e1, e2)}
| e1=expression op=comp e2=expression {Binop(op, e1, e2)}
| e1=expression op=andor e2=expression {Binop(op, e1, e2)}
;
