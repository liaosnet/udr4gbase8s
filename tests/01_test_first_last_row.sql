DROP TABLE IF EXISTS tab_test_first_row;
CREATE TABLE tab_test_first_row
(
  col1 int,
  col2 varchar(255),
  col3 varchar(255)
);
INSERT INTO tab_test_first_row
SELECT mod(LEVEL,7),'test' || mod(LEVEL,5), 'col3' || mod(LEVEL,3)
FROM dual CONNECT BY LEVEL <=100;
update tab_test_first_row set col2 = null,col3 = null where col1 = 1 and col2 = 'test1';
update tab_test_first_row set col2 = null,col3 = null where col1 = 2 and col2 = 'test0';

SELECT col1,first_row(col2),last_row(col2),first_row(col3),last_row(col3)
FROM tab_test_first_row
GROUP BY col1
ORDER BY col1;

/*****

col1 |first_row |last_row |first_row |last_row |
-----|----------|---------|----------|---------|
0    |test2     |test3    |col31     |col32    |
1    |          |test4    |          |col30    |
2    |test2     |         |col32     |         |
3    |test3     |test4    |col30     |col31    |
4    |test4     |test0    |col31     |col32    |
5    |test0     |test1    |col32     |col30    |
6    |test1     |test2    |col30     |col31    |

*****/