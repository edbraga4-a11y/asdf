CREATE OR REPLACE PACKAGE BODY PKG_CLIENTE AS

    PROCEDURE PVT_VALIDAR_DADOS(
        p_nome  VARCHAR2,
        p_email VARCHAR2,
        p_cep   VARCHAR2,
        p_uf    VARCHAR2
    ) IS
    BEGIN
        IF p_nome IS NULL OR TRIM(p_nome) IS NULL THEN
            RAISE_APPLICATION_ERROR(-20001, 'NOME é obrigatório.');
        END IF;

        IF p_email IS NULL OR FN_VALIDAR_EMAIL(p_email) = 0 THEN
            RAISE_APPLICATION_ERROR(-20001, 'EMAIL inválido ou não informado.');
        END IF;

        IF p_cep IS NOT NULL AND LENGTH(FN_NORMALIZAR_CEP(p_cep)) <> 8 THEN
            RAISE_APPLICATION_ERROR(-20001, 'CEP deve conter 8 dígitos.');
        END IF;

        IF p_uf IS NULL THEN
            RAISE_APPLICATION_ERROR(-20001, 'UF é obrigatória.');
        END IF;
    END PVT_VALIDAR_DADOS;

    FUNCTION FN_VALIDAR_EMAIL(p_email VARCHAR2) RETURN NUMBER IS
    BEGIN
        IF REGEXP_LIKE(p_email, '^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$') THEN
            RETURN 1;
        END IF;
        RETURN 0;
    END FN_VALIDAR_EMAIL;

    FUNCTION FN_NORMALIZAR_CEP(p_cep VARCHAR2) RETURN VARCHAR2 IS
    BEGIN
        RETURN REGEXP_REPLACE(p_cep, '[^0-9]', '');
    END FN_NORMALIZAR_CEP;

    PROCEDURE PRC_INSERIR_CLIENTE(
        p_nome       VARCHAR2,
        p_email      VARCHAR2,
        p_cep        VARCHAR2,
        p_logradouro VARCHAR2,
        p_bairro     VARCHAR2,
        p_cidade     VARCHAR2,
        p_uf         VARCHAR2,
        p_ativo      NUMBER DEFAULT 1,
        p_id         OUT NUMBER
    ) IS
        v_cep VARCHAR2(8);
    BEGIN
        PVT_VALIDAR_DADOS(p_nome, p_email, p_cep, p_uf);
        v_cep := CASE WHEN p_cep IS NOT NULL THEN FN_NORMALIZAR_CEP(p_cep) ELSE NULL END;

        INSERT INTO TB_CLIENTE (
            NOME, EMAIL, CEP, LOGRADOURO, BAIRRO, CIDADE, UF, ATIVO
        ) VALUES (
            TRIM(p_nome), LOWER(TRIM(p_email)), v_cep,
            p_logradouro, p_bairro, p_cidade, UPPER(p_uf), p_ativo
        )
        RETURNING ID_CLIENTE INTO p_id;

    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            RAISE_APPLICATION_ERROR(-20002, 'EMAIL já cadastrado para outro cliente.');
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20099, 'Erro ao inserir cliente: ' || SQLERRM);
    END PRC_INSERIR_CLIENTE;

    PROCEDURE PRC_ATUALIZAR_CLIENTE(
        p_id         NUMBER,
        p_nome       VARCHAR2,
        p_email      VARCHAR2,
        p_cep        VARCHAR2,
        p_logradouro VARCHAR2,
        p_bairro     VARCHAR2,
        p_cidade     VARCHAR2,
        p_uf         VARCHAR2,
        p_ativo      NUMBER
    ) IS
        v_cep   VARCHAR2(8);
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1) INTO v_count FROM TB_CLIENTE WHERE ID_CLIENTE = p_id;
        IF v_count = 0 THEN
            RAISE_APPLICATION_ERROR(-20003, 'Cliente não encontrado (ID: ' || p_id || ').');
        END IF;

        PVT_VALIDAR_DADOS(p_nome, p_email, p_cep, p_uf);
        v_cep := CASE WHEN p_cep IS NOT NULL THEN FN_NORMALIZAR_CEP(p_cep) ELSE NULL END;

        UPDATE TB_CLIENTE
        SET    NOME           = TRIM(p_nome),
               EMAIL          = LOWER(TRIM(p_email)),
               CEP            = v_cep,
               LOGRADOURO     = p_logradouro,
               BAIRRO         = p_bairro,
               CIDADE         = p_cidade,
               UF             = UPPER(p_uf),
               ATIVO          = p_ativo,
               DT_ATUALIZACAO = SYSTIMESTAMP
        WHERE  ID_CLIENTE = p_id;

    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            RAISE_APPLICATION_ERROR(-20002, 'EMAIL já cadastrado para outro cliente.');
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20099, 'Erro ao atualizar cliente: ' || SQLERRM);
    END PRC_ATUALIZAR_CLIENTE;

    PROCEDURE PRC_DELETAR_CLIENTE(p_id NUMBER) IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1) INTO v_count FROM TB_CLIENTE WHERE ID_CLIENTE = p_id;
        IF v_count = 0 THEN
            RAISE_APPLICATION_ERROR(-20003, 'Cliente não encontrado (ID: ' || p_id || ').');
        END IF;

        DELETE FROM TB_CLIENTE WHERE ID_CLIENTE = p_id;

    EXCEPTION
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20099, 'Erro ao deletar cliente: ' || SQLERRM);
    END PRC_DELETAR_CLIENTE;

    PROCEDURE PRC_LISTAR_CLIENTES(
        p_nome  VARCHAR2,
        p_email VARCHAR2,
        p_rc    OUT SYS_REFCURSOR
    ) IS
    BEGIN
        OPEN p_rc FOR
            SELECT ID_CLIENTE, NOME, EMAIL, CEP, LOGRADOURO,
                   BAIRRO, CIDADE, UF, ATIVO, DT_CRIACAO, DT_ATUALIZACAO
            FROM   TB_CLIENTE
            WHERE  (p_nome  IS NULL OR UPPER(NOME)  LIKE '%' || UPPER(p_nome)  || '%')
            AND    (p_email IS NULL OR UPPER(EMAIL) LIKE '%' || UPPER(p_email) || '%')
            ORDER BY NOME;
    END PRC_LISTAR_CLIENTES;

END PKG_CLIENTE;
/
