%{

  open Lexing
  open Kawa

%}

%token <int> INT
%token TRUE FALSE
%token NOT
%token PLUS MINUS STAR DIV REM INF INFEQ SUP SUPEQ DIFF AND OR NEW DOT THIS
%token ASSIGN
%token VIRG
%token <string> IDENT
%token MAIN
%token LPAR RPAR BEGIN END SEMI
%token PRINT EQ IF ELSE WHILE
%token EOF

%left OR
%left AND
%left INF INFEQ SUP SUPEQ DIFF EQ
%left PLUS MINUS
%left STAR DIV REM
%nonassoc U_MINUS
%left DOT


%start program
%type <Kawa.program> program

%%

program:
| MAIN BEGIN main=list(instruction) END EOF
    { {classes=[]; globals=[]; main} }
;


instruction:
| PRINT LPAR e=expression RPAR SEMI { Print(e) }
| m=mem ASSIGN e=expression SEMI { Set(m, e)}
| IF LPAR e=expression RPAR BEGIN s=list(instruction) END {If(e,s, [])}
| IF LPAR e=expression RPAR BEGIN s1=list(instruction) END ELSE BEGIN s2=list(instruction) END
          {If(e, s1, s2)}
| WHILE LPAR e=expression RPAR BEGIN s=list(instruction) END {While(e,s)}
;

mem:
| id=IDENT {Var(id)}
| e=expression DOT id=IDENT {Field(e, id)}
;

%inline unop:
| MINUS {Opp}
| NOT {Not}
;

%inline binop :
| PLUS {Add}
| MINUS {Sub}
| STAR {Mul}
| DIV {Div}
| REM {Rem}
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
| m=mem {Get(m)}
| NEW id=IDENT { New(id)}
| NEW id=IDENT LPAR s=separated_list(VIRG, expression) RPAR {NewCstr(id, s)}
(* Unop *)
| op=unop e=expression %prec U_MINUS {Unop(op, e)}

(* Binop *)
| e1=expression op=binop e2=expression {Binop(op, e1, e2)} 
(*| LPAR e1 = expression op=binop e2=expression RPAR {Binop(op, e1, e2)}*)
| LPAR e=expression RPAR { e }
| e1=expression op=comp e2=expression {Binop(op, e1, e2)}
| e1=expression op=andor e2=expression {Binop(op, e1, e2)}
;
