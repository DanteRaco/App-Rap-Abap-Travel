CLASS zcl_virt_element_darc DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES: if_sadl_exit_calc_element_read.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_virt_element_darc IMPLEMENTATION.

  METHOD if_sadl_exit_calc_element_read~get_calculation_info.

    CASE iv_entity.
      WHEN 'ZTRAVEL_CONSUMPTION_DARC'.

        LOOP AT it_requested_calc_elements INTO DATA(ls_requested_calc_elem).

          IF ls_requested_calc_elem = 'PRICEWITHVAT'.
            INSERT CONV #( 'TOTALPRICE' ) INTO TABLE et_requested_orig_elements.
          ENDIF.

        ENDLOOP.

    ENDCASE.


  ENDMETHOD.


  METHOD if_sadl_exit_calc_element_read~calculate.

    DATA: lt_original_data TYPE STANDARD TABLE OF ztravel_consumption_darc WITH DEFAULT KEY.

    lt_original_data = CORRESPONDING #( it_original_data ).

    LOOP AT lt_original_data ASSIGNING FIELD-SYMBOL(<fs_original_data>).

      <fs_original_data>-PriceWitVat = <fs_original_data>-TotalPrice * '1.21'.

    ENDLOOP.

    ct_calculated_data = CORRESPONDING #( lt_original_data ).

    clear lt_original_data.

  ENDMETHOD.



ENDCLASS.
