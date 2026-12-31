%{

  open Lexing
  open Kawa

%}

%token <int> INT
%token <string> IDENT
%token MAIN CLASS EXTENDS ATTRIBUTE VAR METHOD
%token TVOID TINT TBOOL
%token TRUE FALSE NOT AND OR EQ
%token PLUS MINUS STAR DIV REM
%token INF INFEQ SUP SUPEQ DIFF
%token VIRG
%token LPAR RPAR BEGIN END SEMI
%token PRINT IF ELSE WHILE RETURN ASSIGN NEW DOT THIS 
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
| globals=list(var_decl) classes=list(class_def) MAIN BEGIN main=list(instruction) END EOF
    { {classes; globals; main} }
;

class_def:
| CLASS class_name=IDENT BEGIN attributes=list(attr_decl) methods=list(method_def)  END { {class_name; attributes; methods; parent=None} }
| CLASS class_name=IDENT EXTENDS parent=IDENT BEGIN attributes=list(attr_decl) methods=list(method_def) END { {class_name; attributes; methods; parent = Some parent} }
;

var_decl:
| VAR t=typ id=IDENT SEMI {(id, t)}
;

attr_decl:
| ATTRIBUTE t=typ id=IDENT SEMI {(id,t)}
;

param_decl:
| t=typ id=IDENT {(id,t)}
;
method_def:
| METHOD t=typ method_name=IDENT LPAR params=separated_list(VIRG, param_decl) RPAR BEGIN locals=list(var_decl) code=list(instruction) END { {method_name; code; params; locals; return=t} }
;

typ:
| TVOID{TVoid}
| TINT{TInt}
| TBOOL{TBool}
| id=IDENT{TClass(id)}
;

instruction:
| PRINT LPAR e=expression RPAR SEMI { Print(e) }
| m=mem ASSIGN e=expression SEMI { Set(m, e)}
| IF LPAR e=expression RPAR BEGIN s=list(instruction) END {If(e,s, [])}
| IF LPAR e=expression RPAR BEGIN s1=list(instruction) END ELSE BEGIN s2=list(instruction) END
          {If(e, s1, s2)}
| WHILE LPAR e=expression RPAR BEGIN s=list(instruction) END {While(e,s)}
| RETURN e=expression SEMI {Return(e)}
| e=expression SEMI {Expr(e)}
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
| THIS {This}
| m=mem {Get(m)}
(* Unop *)
| op=unop e=expression %prec U_MINUS {Unop(op, e)}

(* Binop *)
| e1=expression op=binop e2=expression {Binop(op, e1, e2)} 
(*| LPAR e1 = expression op=binop e2=expression RPAR {Binop(op, e1, e2)}*)
| LPAR e=expression RPAR { e }
| e1=expression op=comp e2=expression {Binop(op, e1, e2)}
| e1=expression op=andor e2=expression {Binop(op, e1, e2)}

| LPAR e=expression RPAR {e}
| NEW id=IDENT { New(id)}
| NEW id=IDENT LPAR s=separated_list(VIRG, expression) RPAR {NewCstr(id, s)}
| e=expression DOT id=IDENT LPAR s=separated_list(VIRG, expression) RPAR {MethCall(e, id, s)}

;
