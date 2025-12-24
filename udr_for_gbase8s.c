#include "mi.h"
#include "string.h"
#include <stdlib.h>

/**
 * aggregate function : udr_first_row
 * init : iter first in value
 * write by : liaosnet@gbasedbt.com 2025-12-12
 */
mi_lvarchar* udr_first_row_init(dummy, value, fparam)
  mi_lvarchar  *dummy;
  mi_lvarchar  *value;
  MI_FPARAM   *fparam;
{
  char        *first_row  = "##FIRSTROW##";
  mi_lvarchar *str = mi_string_to_lvarchar(first_row);
  return(str);
}

// first_row_iter, if result = "##FIRSTROW##" return value else return result
// HANDLESNULLS need mi_fp_argisnull() !!
mi_lvarchar* udr_first_row_iter(result, value, fparam)
  mi_lvarchar *result;
  mi_lvarchar  *value;
  MI_FPARAM   *fparam;
{
  char  *str_result = NULL;
  char  *first_row  = "##FIRSTROW##";
  if (mi_fp_argisnull(fparam,0) == MI_FALSE){
    str_result = (char *)mi_lvarchar_to_string(result);
    if (stcmpr(first_row,str_result) == 0){
      if (mi_fp_argisnull(fparam,1) == MI_TRUE){
        mi_fp_setreturnisnull(fparam, 0, MI_TRUE);
        return(NULL);
      } else {
        return(value);
      }
    }
  }
  return result;
}

// first_row_combine / last_row_combine
mi_lvarchar* udr_first_row_combine(p1, p2, fparam)
  mi_lvarchar *p1;
  mi_lvarchar *p2;
  MI_FPARAM   *fparam;
{
  mi_fp_setreturnisnull(fparam, 0, MI_TRUE);
  return(NULL);
}

// last_row_iter return: value
// HANDLESNULLS need mi_fp_argisnull() !!
mi_lvarchar* udr_last_row_iter(result, value, fparam)
  mi_lvarchar *result;
  mi_lvarchar *value;
  MI_FPARAM   *fparam;
{
  if (mi_fp_argisnull(fparam,1) == MI_TRUE){
    mi_fp_setreturnisnull(fparam, 0, MI_TRUE);
    return(NULL);
  } else {
    return(value);
  }
}

/**
 * cast function : cast boolean to int
 * write by : liaosnet@gbasedbt.com 2025-12-15
 */
mi_integer udr_cast_bool_integer(value, fparam)
  mi_boolean   value;
  MI_FPARAM   *fparam;
{
  if(value == MI_FALSE){
    return(0);
  } else {
    return(1);
  }
}

/**
 * cast function : cast int to boolean;
 * write by : liaosnet@gbasedbt.com 2025-12-15
 */
mi_boolean udr_cast_integer_bool(value, fparam)
  mi_integer    value;
  MI_FPARAM   *fparam;
{
  if(value == 0){
    return(MI_FALSE);
  } else {
    return(MI_TRUE);
  }
}

/**
 * aggregate function : udr_wm_concat only with delimiter ','
 * init : iter result
 * write by : liaosnet@gbasedbt.com 2025-12-22
 */
mi_lvarchar* udr_wm_concat_init(dummy, delimiter, fparam)
  mi_lvarchar *dummy;
  mi_lvarchar *delimiter;
  MI_FPARAM   *fparam;
{
  mi_lvarchar *ret_val = NULL;
  char        *str_del, *tmpstr;
  int         len_del;
  
  tmpstr = NULL;
  ret_val = mi_new_var(12);
  str_del = (char *)mi_lvarchar_to_string(delimiter);
  len_del = stleng(str_del);
  if (str_del == NULL || mi_fp_argisnull(fparam,1) == MI_TRUE || len_del == 0){
    tmpstr = (char *)mi_alloc(2);
    tmpstr[0] = '0'; tmpstr[1] = '\0';
    mi_set_varlen(ret_val,stleng(tmpstr));
    mi_set_vardata(ret_val,tmpstr);
    goto FINISHED;
  }
  tmpstr = (char *)mi_alloc(len_del+2);
  snprintf(tmpstr,len_del+2,"%d%s",len_del,str_del);
  ret_val = mi_string_to_lvarchar(tmpstr);

  FINISHED:
  if (str_del) mi_free(str_del); str_del = NULL;
  if (tmpstr) mi_free(tmpstr); tmpstr = NULL;
  return(ret_val);
}

// udr_wm_concat_iter,  result not null
// TODO: may memory header block !!!!
// not HANDLESNULLS
mi_lvarchar* udr_wm_concat_iter(result, value, fparam)
  mi_lvarchar *result;
  mi_lvarchar  *value;
  MI_FPARAM   *fparam;
{  
  mi_lvarchar *ret_val;
  char        *str_result, *str_value, *str_del, *tmpstr, first_char;
  int         i, len_del;
  
  ret_val = mi_new_var(4096);
  str_result = (char *)mi_lvarchar_to_string(result);
  str_value  = (char *)mi_lvarchar_to_string(value);
  str_del = NULL;
  tmpstr = NULL;
  if (str_value == NULL || mi_fp_argisnull(fparam,1) == MI_TRUE){
    mi_set_varlen(ret_val,stleng(str_result));
    mi_set_vardata(ret_val,str_result);
    goto FINISHED;
  }
  first_char = str_result[0];
  if (first_char < '0' || first_char > '9'){
    mi_fp_setreturnisnull(fparam, 0, MI_TRUE);
    goto FINISHED; 
  }
  len_del = first_char - '0';
  if (len_del == 0){
    tmpstr = (char *)mi_alloc(4096);
    snprintf(tmpstr,4096,"%s%s",str_result,str_value);
    mi_set_varlen(ret_val,stleng(tmpstr));
    mi_set_vardata(ret_val,tmpstr);
    goto FINISHED;
  }
  str_del = (char *)mi_alloc(len_del+1);
  for(i=0;i<len_del;i++){
    str_del[i] = str_result[i+1];
  }
  str_del[len_del] = '\0';
  tmpstr = (char *)mi_alloc(4096);
  snprintf(tmpstr,4096,"%s%s%s",str_result,str_del,str_value);
  mi_set_varlen(ret_val,stleng(tmpstr));
  mi_set_vardata(ret_val,tmpstr);
  
  FINISHED:
    if (str_result) mi_free(str_result); str_result = NULL;
    if (str_value)  mi_free(str_value);  str_value  = NULL;
    if (str_del)    mi_free(str_del);    str_del    = NULL;
    if (tmpstr)     mi_free(tmpstr);     tmpstr     = NULL;
    return(ret_val);
}

// udr_wm_concat_combine 
mi_lvarchar* udr_wm_concat_combine(p1, p2, fparam)
  mi_lvarchar     *p1;
  mi_lvarchar     *p2;
  MI_FPARAM   *fparam;
{
  
  return(udr_wm_concat_iter(p1, p2));
};

// udr_wm_concat_final 
// remove len_del && str_del && str_del
mi_lvarchar* udr_wm_concat_final(final, fparam)
  mi_lvarchar  *final;
  MI_FPARAM   *fparam;
{
  mi_lvarchar *ret_val;
  char        *str_final, first_char;
  int         len_del;
  
  ret_val = mi_new_var(4096);
  str_final = (char *)mi_lvarchar_to_string(final);
  if (str_final == NULL || mi_fp_argisnull(fparam,0) == MI_TRUE){
    mi_fp_setreturnisnull(fparam, 0, MI_TRUE);
    goto FINISHED; 
  }
  first_char = str_final[0];
  if (first_char < '0' || first_char > '9'){
    mi_fp_setreturnisnull(fparam, 0, MI_TRUE);
    goto FINISHED; 
  }
  len_del = first_char - '0';
  mi_set_varlen(ret_val,stleng(str_final) - len_del - len_del - 1);
  mi_set_vardata(ret_val,str_final + len_del + len_del + 1);

  FINISHED:
    if(str_final) mi_free(str_final); str_final = NULL;

    return(ret_val);
};