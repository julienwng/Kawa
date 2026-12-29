open Kawa

exception Error of string
let error s = raise (Error s)
let type_error ty_actual ty_expected =
  error (Printf.sprintf "expected %s, got %s"
           (typ_to_string ty_expected) (typ_to_string ty_actual))

module Env = Map.Make(String)
type tenv = typ Env.t

let add_env l tenv =
  List.fold_left (fun env (x, t) -> Env.add x t env) tenv l

let typecheck_prog p =
  let tenv = add_env p.globals Env.empty in

  let rec check e typ tenv =
    let typ_e = type_expr e tenv in
    if typ_e <> typ then type_error typ_e typ

  and type_expr e tenv = match e with
    | Int _  -> TInt
    | Bool _ -> TBool
    | Unop(Opp, e) -> 
      check e TInt tenv;
      TInt
    | Unop(Not, e) ->
      check e TBool tenv;
      TBool
    | Binop((Add | Sub | Mul | Div | Rem), e1, e2) ->
      check e1 TInt tenv;
      check e2 TInt tenv;
      TInt
    | Binop((Lt | Le | Gt | Ge), e1, e2) ->
      check e1 TInt tenv;
      check e2 TInt tenv;
      TBool
    | Binop((And | Or), e1, e2) ->
      check e1 TBool tenv;
      check e2 TBool tenv;
      TBool
    | Binop((Eq | Neq), e1, e2) ->
      let t1 = type_expr e1 tenv in
      let t2 = type_expr e2 tenv in
      if t1 <> t2 then type_error t2 t1;
      TBool
    | Get m -> type_mem_access m tenv
    | _ -> failwith "case not implemented in type_expr"

  and type_mem_access m tenv = match m with
    | Var x -> Env.find x tenv
    | Field (f, s) -> failwith "TODO attributs d'un objet"
    | _ -> failwith "case not implemented in type_mem_access"
  in

  let rec check_instr i ret tenv = match i with
    | Print e -> check e TInt tenv
    | _ -> failwith "case not implemented in check_instr"
  and check_seq s ret tenv =
    List.iter (fun i -> check_instr i ret tenv) s
  in

  check_seq p.main TVoid tenv
