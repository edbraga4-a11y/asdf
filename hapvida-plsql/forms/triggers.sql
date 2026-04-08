-- ============================================================
-- WHEN-NEW-FORM-INSTANCE
-- ============================================================
:BLOCO_CLIENTE.ATIVO := 1;


-- ============================================================
-- WHEN-BUTTON-PRESSED: NOVO
-- ============================================================
CLEAR_FORM(NO_VALIDATE);
:BLOCO_CLIENTE.ID_CLIENTE := NULL;
:BLOCO_CLIENTE.ATIVO      := 1;
GO_ITEM('BLOCO_CLIENTE.NOME');


-- ============================================================
-- WHEN-BUTTON-PRESSED: SALVAR
-- ============================================================
DECLARE
    v_id  NUMBER := :BLOCO_CLIENTE.ID_CLIENTE;
    v_ret NUMBER;
BEGIN
    IF NOT FORM_SUCCESS THEN RETURN; END IF;

    IF v_id IS NULL THEN
        PKG_CLIENTE.PRC_INSERIR_CLIENTE(
            p_nome        => :BLOCO_CLIENTE.NOME,
            p_email       => :BLOCO_CLIENTE.EMAIL,
            p_cep         => :BLOCO_CLIENTE.CEP,
            p_logradouro  => :BLOCO_CLIENTE.LOGRADOURO,
            p_bairro      => :BLOCO_CLIENTE.BAIRRO,
            p_cidade      => :BLOCO_CLIENTE.CIDADE,
            p_uf          => :BLOCO_CLIENTE.UF,
            p_ativo       => :BLOCO_CLIENTE.ATIVO,
            p_id          => v_ret
        );
        :BLOCO_CLIENTE.ID_CLIENTE := v_ret;
    ELSE
        PKG_CLIENTE.PRC_ATUALIZAR_CLIENTE(
            p_id          => v_id,
            p_nome        => :BLOCO_CLIENTE.NOME,
            p_email       => :BLOCO_CLIENTE.EMAIL,
            p_cep         => :BLOCO_CLIENTE.CEP,
            p_logradouro  => :BLOCO_CLIENTE.LOGRADOURO,
            p_bairro      => :BLOCO_CLIENTE.BAIRRO,
            p_cidade      => :BLOCO_CLIENTE.CIDADE,
            p_uf          => :BLOCO_CLIENTE.UF,
            p_ativo       => :BLOCO_CLIENTE.ATIVO
        );
    END IF;

    COMMIT;
    MESSAGE('Cliente salvo com sucesso!');

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        MESSAGE(SUBSTR(SQLERRM, INSTR(SQLERRM, ':') + 2));
        RAISE FORM_TRIGGER_FAILURE;
END;


-- ============================================================
-- WHEN-BUTTON-PRESSED: EXCLUIR
-- ============================================================
DECLARE
    v_resp VARCHAR2(1);
BEGIN
    v_resp := SHOW_ALERT('ALERTA_CONFIRMAR');
    IF v_resp = ALERT_BUTTON1 THEN
        PKG_CLIENTE.PRC_DELETAR_CLIENTE(:BLOCO_CLIENTE.ID_CLIENTE);
        COMMIT;
        CLEAR_FORM(NO_VALIDATE);
        MESSAGE('Cliente excluído com sucesso.');
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        MESSAGE(SUBSTR(SQLERRM, INSTR(SQLERRM, ':') + 2));
        RAISE FORM_TRIGGER_FAILURE;
END;


-- ============================================================
-- WHEN-BUTTON-PRESSED: PESQUISAR
-- ============================================================
DECLARE
    v_rc SYS_REFCURSOR;
BEGIN
    PKG_CLIENTE.PRC_LISTAR_CLIENTES(
        p_nome  => :BLOCO_FILTRO.NOME,
        p_email => :BLOCO_FILTRO.EMAIL,
        p_rc    => v_rc
    );
    MESSAGE('Pesquisa realizada com sucesso.');
EXCEPTION
    WHEN OTHERS THEN
        MESSAGE(SUBSTR(SQLERRM, INSTR(SQLERRM, ':') + 2));
        RAISE FORM_TRIGGER_FAILURE;
END;


-- ============================================================
-- WHEN-BUTTON-PRESSED: CANCELAR
-- ============================================================
ROLLBACK;
CLEAR_FORM(NO_VALIDATE);


-- ============================================================
-- WHEN-VALIDATE-ITEM: EMAIL
-- ============================================================
DECLARE
    v_ok NUMBER;
BEGIN
    v_ok := PKG_CLIENTE.FN_VALIDAR_EMAIL(:BLOCO_CLIENTE.EMAIL);
    IF v_ok = 0 THEN
        MESSAGE('E-mail inválido. Informe no formato usuario@dominio.com');
        RAISE FORM_TRIGGER_FAILURE;
    END IF;
END;


-- ============================================================
-- WHEN-VALIDATE-ITEM: CEP
-- ============================================================
DECLARE
    v_cep VARCHAR2(8);
BEGIN
    IF :BLOCO_CLIENTE.CEP IS NOT NULL THEN
        v_cep := PKG_CLIENTE.FN_NORMALIZAR_CEP(:BLOCO_CLIENTE.CEP);
        IF LENGTH(v_cep) <> 8 THEN
            MESSAGE('CEP deve conter 8 dígitos numéricos.');
            RAISE FORM_TRIGGER_FAILURE;
        END IF;
        :BLOCO_CLIENTE.CEP := v_cep;
    END IF;
END;


-- ============================================================
-- ON-ERROR
-- ============================================================
DECLARE
    v_err_code NUMBER        := ERROR_CODE;
    v_err_msg  VARCHAR2(512) := ERROR_TEXT;
BEGIN
    IF v_err_code = 40508 THEN
        MESSAGE('Operação não permitida: verifique os dados informados.');
    ELSIF v_err_code = 40735 THEN
        MESSAGE(v_err_msg);
    ELSE
        MESSAGE('Erro [' || v_err_code || ']: ' || v_err_msg);
    END IF;
    RAISE FORM_TRIGGER_FAILURE;
END;
