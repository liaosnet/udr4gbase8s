-- BEGIN aggregate first_row
-- function: my_first_row_init
DROP FUNCTION IF EXISTS my_first_row_init;
CREATE dba FUNCTION my_first_row_init(gbasedbt.lvarchar)
  RETURNING gbasedbt.lvarchar WITH(NOT VARIANT,PARALLELIZABLE,HANDLESNULLS)
  EXTERNAL NAME "$GBASEDBTDIR/udr/libudr4gbase8s.udr(udr_first_row_init)" 
  language C;

-- function: my_first_row_iter 
DROP FUNCTION IF EXISTS my_first_row_iter;
CREATE dba FUNCTION  my_first_row_iter(gbasedbt.lvarchar, gbasedbt.lvarchar)
  RETURNING gbasedbt.lvarchar WITH(NOT VARIANT,PARALLELIZABLE,HANDLESNULLS)
  EXTERNAL NAME "$GBASEDBTDIR/udr/libudr4gbase8s.udr(udr_first_row_iter)" 
  language C;

-- function: my_first_row_combine  
DROP FUNCTION IF EXISTS my_first_row_combine;
CREATE dba FUNCTION  my_first_row_combine(gbasedbt.lvarchar, gbasedbt.lvarchar)
  RETURNING gbasedbt.lvarchar WITH(NOT VARIANT,PARALLELIZABLE,HANDLESNULLS)
  EXTERNAL NAME "$GBASEDBTDIR/udr/libudr4gbase8s.udr(udr_first_row_combine)" 
  language C;

-- aggregate first_row
DROP aggregate if exists first_row;
create aggregate first_row with
(
  INIT = my_first_row_init,
  ITER = my_first_row_iter,
  COMBINE = my_first_row_combine
);
-- END aggregate first_row

-- BEGIN aggregate last_row
-- function: my_first_row_iter 
DROP FUNCTION IF EXISTS my_last_row_iter;
CREATE dba FUNCTION  my_last_row_iter(gbasedbt.lvarchar, gbasedbt.lvarchar)
  RETURNING gbasedbt.lvarchar WITH(NOT VARIANT,PARALLELIZABLE,HANDLESNULLS)
  EXTERNAL NAME "$GBASEDBTDIR/udr/libudr4gbase8s.udr(udr_last_row_iter)" 
  language C;

-- aggregate last_row
DROP aggregate if exists last_row;
create aggregate last_row with
(
  INIT = my_first_row_init,
  ITER = my_last_row_iter,
  COMBINE = my_first_row_combine
);
-- END aggregate last_row

