open Kawa

type value =
  | VInt  of int
  | VBool of bool
  | VObj  of obj
  | Null
and obj = {
  cls:    string;
  fields: (string, value) Hashtbl.t;
}

exception Error of string
exception Return of value

let exec_prog (p: program): unit =
  let env = Hashtbl.create 16 in
  List.iter (fun (x, _) -> Hashtbl.add env x Null) p.globals;
  
  let rec eval_call f this args =
    failwith "eval_call not implemented"

  and exec_seq s lenv =
    let rec evali e = match eval e with
      | VInt n -> n
      | _ -> assert false
    and evalb e = match eval e with
      | VBool b -> b
      | _ -> assert false
    and evalo e = match eval e with
      | VObj o -> o
      | _ -> assert false
        
    and eval (e: expr): value = match e with
      | Int n  -> VInt n
      | Bool b -> VBool b
      | Unop(Opp, e) -> VInt ( - (evali e))
      | Unop(Not, e) -> VBool( not (evalb e) ) 
      
      | Binop(Add | Sub | Mul | Div | Rem as op, e1, e2) -> 
         let binop = match op with
         | Add -> (+)
         | Sub -> (-)
         | Mul -> ( * )
         | Div -> (/)
         | Rem -> (mod)
         | _ -> assert false
      in 
        VInt(binop (evali e1) (evali e2))

      | Binop(Lt | Le | Gt | Eq | Neq as op, e1, e2) ->
        let binop = match op with
        | Lt -> (<)
        | Le -> (<=)
        | Gt -> (>)
        | Ge -> (>=)
        | Eq -> (==)
        | Neq -> (<>)
        | _ -> assert false
      in
       VBool(binop (evali e1) (evali e2))

      | Binop(And | Or as op, e1, e2) ->
        let binop = match op with 
        | And -> (&&)
        | Or -> (||)
        | _ -> assert false
      in
       VBool (binop (evalb e1) (evalb e2))
      
      | _ -> failwith "case not implemented in eval"
    in
    
    let rec exec (i: instr): unit = match i with
      | Print e -> Printf.printf "%d\n" (evali e)
      | If(e,s1,s2) -> if (evalb e) then (exec_seq s1) else (exec_seq s2)
      | While(e,s) -> let rec w e s = if (evalb e) then (exec_seq s) in w e s
      | _ -> failwith "case not implemented in exec"
    and exec_seq s = 
      List.iter exec s
    in

    exec_seq s
  in
  
  exec_seq p.main (Hashtbl.create 1)
