#include "mi.h"
#include "string.h"
#include <stdlib.h>

// first_row_init: init iter result
mi_lvarchar* udr_first_row_init(mi_lvarchar* dummy)
{
  char  *first_row  = "##FIRSTROW##";
  dummy = mi_string_to_lvarchar(first_row);
  return dummy;
}

// first_row_iter, if result = "##FIRSTROW##" return value else return result
mi_lvarchar* udr_first_row_iter(mi_lvarchar* result, mi_lvarchar* value)
{
  int   len_result  = 0;
  char  *str_result = NULL;
  char  *first_row  = "##FIRSTROW##";

  str_result = (char *)mi_lvarchar_to_string(result);
  if (str_result == NULL){
    goto FINISHED;
  }
  len_result = strlen(str_result);
  // return value
  if(len_result == 12 && strncmp(str_result,first_row,12) == 0) {
    str_result  = (char *)mi_lvarchar_to_string(value);
    if(str_result == NULL){
      result = NULL;
    } else {
      result = value;
    }
  }

FINISHED:
  if(str_result) mi_free(str_result); str_result = NULL;

  return result;
}

// first/last_row_combine return: null
mi_lvarchar* udr_first_row_combine(mi_lvarchar* p1, mi_lvarchar* p2)
{
  return NULL;
};

// last_row_iter return: value
mi_lvarchar* udr_last_row_iter(mi_lvarchar* result, mi_lvarchar* value)
{
  return value;
}

