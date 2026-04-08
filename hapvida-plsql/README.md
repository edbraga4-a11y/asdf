# Teste Técnico — Oracle Forms & PL/SQL (Hapvida)

Cadastro de clientes (CRUD) em Oracle Forms com camada PL/SQL.

## Stack

- Oracle Forms 12c (ou 11g)
- Oracle Database XE 19c/21c

## Estrutura

```
hapvida-plsql/
├── sql/
│   ├── create.sql             # Tabelas, sequence, trigger, log
│   ├── drop.sql               # Remoção de todos os objetos
│   ├── pkg_cliente_spec.sql   # Package PKG_CLIENTE — specification
│   └── pkg_cliente_body.sql   # Package PKG_CLIENTE — body
└── forms/
    └── triggers.sql           # Triggers do módulo Oracle Forms
```

## Como executar

### 1. Criar objetos de banco

```sql
@sql/create.sql
@sql/pkg_cliente_spec.sql
@sql/pkg_cliente_body.sql
```

### 2. Remover objetos de banco

```sql
@sql/drop.sql
```

### 3. Forms

Abra o Forms Builder, crie o módulo `cliente.fmb` e copie cada bloco de `forms/triggers.sql` na trigger correspondente:

| Trigger                  | Elemento              |
|--------------------------|-----------------------|
| WHEN-NEW-FORM-INSTANCE   | Módulo                |
| WHEN-BUTTON-PRESSED      | Botões: NOVO, SALVAR, EXCLUIR, PESQUISAR, CANCELAR |
| WHEN-VALIDATE-ITEM       | Itens: EMAIL, CEP     |
| ON-ERROR                 | Módulo                |

## Códigos de erro padronizados

| Código   | Significado                        |
|----------|------------------------------------|
| -20001   | Validação de entrada               |
| -20002   | Violação de unicidade (e-mail)     |
| -20003   | Registro não encontrado            |
| -20099   | Erro genérico / inesperado         |
