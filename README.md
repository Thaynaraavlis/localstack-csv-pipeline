# Pipeline de Processamento de CSV com AWS Lambda, S3 e DynamoDB (no LocalStack)

Este projeto simula um pipeline de processamento de dados "serverless" completo, utilizando o LocalStack para emular os servicos da AWS localmente.

O objetivo e processar arquivos CSV de clientes enviados para um bucket S3, validar os dados usando uma funcao Lambda e salvar os registros validos em uma tabela do DynamoDB.

## Fluxo do Pipeline

[amostra.csv] -> [bucket-entrada] --(GATILHO)--> [Lambda: processador-csv] --(Salva)--> [DynamoDB: Clientes] --(Move)--> [bucket-processados]

## Recursos AWS (Simulados)

* S3: `bucket-entrada` (Recebe os arquivos)
* S3: `bucket-processados` (Armazena arquivos processados)
* Lambda: `processador-csv` (Contem a logica de validacao em Python)
* DynamoDB: `Clientes` (Armazena os dados validos)

---

## Como Configurar e Executar (Windows)

Este guia foi feito para um ambiente Windows (`cmd`) e resolve varios problemas comuns.

### Pre-requisitos

1.  Docker Desktop (com WSL 2)
2.  Python
3.  `pip install localstack awscli awscli-local`

---

### Instrucoes de Uso

Use dois terminais `cmd`.

#### Terminal 1: O "Ouvinte" (Logs do LocalStack)

1.  Abra um `cmd`.
2.  Defina o volume:
    `set LOCALSTACK_VOLUME_DIR=C:\localstack-data`
3.  Inicie o LocalStack para ver os logs:
    `py -m localstack.cli.main start`
4.  Espere ate ele mostrar `Ready.` e deixe este terminal aberto.

#### Terminal 2: O "Provocador" (Nossos Comandos)

1.  Abra outro `cmd`.
2.  Entre na pasta do projeto:
    `cd C:\Users\thayn\meu-projeto-aws`
3.  Execute o script `setup_windows.bat` para construir a infraestrutura:
    `.\setup_windows.bat`

#### Fase 4: Testar o Pipeline

1.  Use o `awslocal` para fazer o upload do `amostra.csv`:
    (Ajuste o caminho abaixo para o seu Python/awslocal)
    `C:\Users\thayn\AppData\Local\Python\pythoncore-3.14-64\python.exe C:\Users\thayn\AppData\Local\Python\pythoncore-3.14-64\Scripts\awslocal s3 cp amostra.csv s3://bucket-entrada/`

#### Fase 5: Verificar os Resultados

1.  Olhe o **Terminal 1** para ver os logs do Lambda.
2.  No **Terminal 2**, verifique se o S3 esta limpo:
    `C:\Users\thayn\...\awslocal s3 ls s3://bucket-entrada/` (Deve estar vazio)
3.  Verifique se o S3 de processados recebeu o arquivo:
    `C:\Users\thayn\...\awslocal s3 ls s3://bucket-processados/` (Deve mostrar `amostra.csv`)
4.  Verifique o DynamoDB:
    `C:\Users\thayn\...\awslocal dynamodb scan --table-name Clientes`
5.  Voce deve ver os 2 clientes validos (Ana Silva e Bruno Costa).
