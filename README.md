# DIO - Transações, Recovery e Backup de Banco de Dados

## Objetivo
Este projeto apresenta a implementação de transações no MySQL com controle manual de commit e rollback, além da documentação dos procedimentos de backup e recovery executados via terminal.

## Arquivos do projeto

### 03_transactions_recovery.sql
Contém:
- Transações com:
  - INSERT
  - SELECT
  - UPDATE
  - DELETE
- Controle com:
  - START TRANSACTION
  - COMMIT
  - ROLLBACK
  - SAVEPOINT
- Stored procedures com tratamento de erro transacional

### 04_backup_recovery_commands.sql
Contém:
- Comandos de terminal para:
  - Backup completo
  - Backup lógico da estrutura
  - Backup lógico dos dados
  - Backup de todos os bancos
  - Recovery em novos bancos
  - Validação pós-restauração

## Recursos utilizados
- MySQL
- mysqldump
- mysql client
- Stored Procedures
- Controle transacional

## Cenários implementados
- Transação com rollback total
- Transação com commit
- Transação com rollback parcial via savepoint
- Procedure com rollback total em caso de erro
- Procedure com rollback parcial controlado
- Backup completo de múltiplos bancos
- Recovery em bancos novos com CREATE DATABASE IF NOT EXISTS

## Observação
Os comandos de backup e recovery foram documentados em arquivo próprio, conforme solicitado no desafio, para evidenciar todo o processo executado via terminal.
