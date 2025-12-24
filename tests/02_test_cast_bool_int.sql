DROP TABLE IF EXISTS tab_test_bool_int;
CREATE TABLE tab_test_bool_int
(
  col1 int,
  col2 boolean
);
insert into tab_test_bool_int values (1,'t'),(2,'f'),(3,null),(4,1),(5,0),(6,null);
update tab_test_bool_int set col2 = 1 where col1 = 2;
select * from tab_test_bool_int;

/*****

col1 |col2  |
-----|------|
1    |true  |
2    |true  |
3    |      |
4    |true  |
5    |false |
6    |      |

*****/