-- BEGIN aggregate first_row
-- function: udr_first_row_init
DROP FUNCTION IF EXISTS udr_first_row_init(gbasedbt.lvarchar,gbasedbt.lvarchar);
CREATE dba FUNCTION udr_first_row_init(gbasedbt.lvarchar,gbasedbt.lvarchar default '')
  RETURNING gbasedbt.lvarchar WITH(NOT VARIANT,HANDLESNULLS)
  EXTERNAL NAME "$GBASEDBTDIR/udr/libudr4gbase8s.udr(udr_first_row_init)" 
  language C;

-- function: udr_first_row_iter 
DROP FUNCTION IF EXISTS udr_first_row_iter(gbasedbt.lvarchar,gbasedbt.lvarchar);
CREATE dba FUNCTION  udr_first_row_iter(gbasedbt.lvarchar, gbasedbt.lvarchar)
  RETURNING gbasedbt.lvarchar WITH(NOT VARIANT,HANDLESNULLS)
  EXTERNAL NAME "$GBASEDBTDIR/udr/libudr4gbase8s.udr(udr_first_row_iter)" 
  language C;

-- function: udr_first_row_combine
DROP FUNCTION IF EXISTS udr_first_row_combine(gbasedbt.lvarchar,gbasedbt.lvarchar);
CREATE dba FUNCTION  udr_first_row_combine(gbasedbt.lvarchar, gbasedbt.lvarchar)
  RETURNING gbasedbt.lvarchar WITH(NOT VARIANT,HANDLESNULLS)
  EXTERNAL NAME "$GBASEDBTDIR/udr/libudr4gbase8s.udr(udr_first_row_combine)" 
  language C;

-- aggregate first_row
DROP aggregate if exists first_row;
create aggregate first_row with
(
  INIT = udr_first_row_init,
  ITER = udr_first_row_iter,
  COMBINE = udr_first_row_combine,
  HANDLESNULLS
);
-- END aggregate first_row

-- BEGIN aggregate last_row
-- function: udr_first_row_iter 
DROP FUNCTION IF EXISTS udr_last_row_iter(gbasedbt.lvarchar,gbasedbt.lvarchar);
CREATE dba FUNCTION  udr_last_row_iter(gbasedbt.lvarchar, gbasedbt.lvarchar)
  RETURNING gbasedbt.lvarchar WITH(NOT VARIANT,HANDLESNULLS)
  EXTERNAL NAME "$GBASEDBTDIR/udr/libudr4gbase8s.udr(udr_last_row_iter)" 
  language C;

-- aggregate last_row
DROP aggregate if exists last_row;
create aggregate last_row with
(
  INIT = udr_first_row_init,
  ITER = udr_last_row_iter,
  COMBINE = udr_first_row_combine,
  HANDLESNULLS
);
-- END aggregate last_row

-- BEGIN cast bool to int and cast int to bool
drop function if exists udr_cast_bool_integer(gbasedbt.boolean);
create dba function udr_cast_bool_integer(gbasedbt.boolean)
  RETURNING integer with (not variant,HANDLESNULLS)
  EXTERNAL NAME "$GBASEDBTDIR/udr/libudr4gbase8s.udr(udr_cast_bool_integer)" 
  language C;

drop function if exists udr_cast_integer_bool(integer);
create dba function udr_cast_integer_bool(integer)
  RETURNING gbasedbt.boolean with (not variant,HANDLESNULLS)
  EXTERNAL NAME "$GBASEDBTDIR/udr/libudr4gbase8s.udr(udr_cast_integer_bool)" 
  language C;
create IMPLICIT cast if not exists (boolean as int with udr_cast_bool_integer);

create IMPLICIT cast if not exists (int as boolean with udr_cast_integer_bool);
-- END cast bool to int and cast int to bool

-- BEGIN aggregate my_wm_concat
-- function: udr_wm_concat_init
DROP FUNCTION IF EXISTS udr_wm_concat_init(gbasedbt.lvarchar,gbasedbt.lvarchar);
CREATE dba FUNCTION udr_wm_concat_init(gbasedbt.lvarchar, gbasedbt.lvarchar default ',')
  RETURNING gbasedbt.lvarchar WITH(NOT VARIANT,PARALLELIZABLE,HANDLESNULLS)
  EXTERNAL NAME "$GBASEDBTDIR/udr/libudr4gbase8s.udr(udr_wm_concat_init)" 
  language C;

-- function: udr_wm_concat_iter
DROP FUNCTION IF EXISTS udr_wm_concat_iter(gbasedbt.lvarchar,gbasedbt.lvarchar);
CREATE dba FUNCTION  udr_wm_concat_iter(gbasedbt.lvarchar, gbasedbt.lvarchar)
  RETURNING gbasedbt.lvarchar WITH(NOT VARIANT,PARALLELIZABLE,HANDLESNULLS)
  EXTERNAL NAME "$GBASEDBTDIR/udr/libudr4gbase8s.udr(udr_wm_concat_iter)" 
  language C;

-- function: udr_wm_concat_combine  
DROP FUNCTION IF EXISTS udr_wm_concat_combine(gbasedbt.lvarchar,gbasedbt.lvarchar);
CREATE dba FUNCTION  udr_wm_concat_combine(gbasedbt.lvarchar, gbasedbt.lvarchar)
  RETURNING gbasedbt.lvarchar WITH(NOT VARIANT,PARALLELIZABLE,HANDLESNULLS)
  EXTERNAL NAME "$GBASEDBTDIR/udr/libudr4gbase8s.udr(udr_wm_concat_combine)" 
  language C;

-- function: udr_wm_concat_final
DROP FUNCTION IF EXISTS udr_wm_concat_final(gbasedbt.lvarchar);
CREATE dba FUNCTION  udr_wm_concat_final(gbasedbt.lvarchar)
  RETURNING gbasedbt.lvarchar WITH(NOT VARIANT,PARALLELIZABLE,HANDLESNULLS)
  EXTERNAL NAME "$GBASEDBTDIR/udr/libudr4gbase8s.udr(udr_wm_concat_final)"
  language C;

-- aggregate wm_concat_ws
DROP aggregate if exists my_wm_concat;
DROP aggregate if exists wm_concat_ws;
create aggregate wm_concat_ws with
(
  INIT = udr_wm_concat_init,
  ITER = udr_wm_concat_iter,
  COMBINE = udr_wm_concat_combine,
  FINAL   = udr_wm_concat_final
);
-- END aggregate my_wm_concat
