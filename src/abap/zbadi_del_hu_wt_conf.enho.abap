*&---------------------------------------------------------------------*
*& Enhancement Implementation: ZBADI_DEL_HU_WT_CONF
*& BAdI Definition   : /SCWM/EX_WT_CONF
*& Enhancement Spot  : /SCWM/ES_WT_CONF
*& Implementation    : ZCL_BADI_DEL_HU_WT_CONF
*&
*& Scop:
*&   Dupa confirmarea unui Warehouse Task (WT) la destination bin,
*&   HU-ul asociat bin-ului de destinatie este sters automat din sistem.
*&
*& Pasi activare in SAP:
*&   1. SE18  -> deschide BAdI definition /SCWM/EX_WT_CONF
*&   2. SE19  -> creaza implementare noua ZBADI_DEL_HU_WT_CONF
*&   3. Seteaza clasa de implementare: ZCL_BADI_DEL_HU_WT_CONF
*&   4. Activeaza implementarea
*&---------------------------------------------------------------------*
