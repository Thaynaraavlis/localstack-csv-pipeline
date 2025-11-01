@echo off
echo --- 1. Definindo Variaveis ---
echo ATENCAO: Este script assume que o 'awslocal' esta no caminho abaixo.
echo Edite este arquivo se seu caminho do Python for diferente.
echo.

REM !! IMPORTANTE !! Ajuste este caminho se o seu Python foi instalado em outro lugar.
set AWSLOCAL_CMD=C:\Users\thayn\AppData\Local\Python\pythoncore-3.14-64\python.exe C:\Users\thayn\AppData\Local\Python\pythoncore-3.14-64\Scripts\awslocal

set BUCKET_ENTRADA=bucket-entrada
set BUCKET_PROCESSADOS=bucket-processados
set TABELA_DYNAMO=Clientes
set FUNCAO_LAMBDA=processador-csv
set ZIP_FILE=lambda-package.zip
set DIR_LAMBDA=src-lambda

echo --- 2. Criando Buckets S3 ---
%AWSLOCAL_CMD% s3 mb s3://%BUCKET_ENTRADA%
%AWSLOCAL_CMD% s3 mb s3://%BUCKET_PROCESSADOS%

echo --- 3. Criando Tabela DynamoDB ---
%AWSLOCAL_CMD% dynamodb create-table ^
    --table-name %TABELA_DYNAMO% ^
    --attribute-definitions AttributeName=email,AttributeType=S ^
    --key-schema AttributeName=email,KeyType=HASH ^
    --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5

echo --- 4. Empacotando o codigo Lambda (Zipando)... ---
powershell Compress-Archive -Path %DIR_LAMBDA%\* -DestinationPath %ZIP_FILE% -Force

echo --- 5. Criando a Funcao Lambda ---
%AWSLOCAL_CMD% lambda create-function ^
    --function-name %FUNCAO_LAMBDA% ^
    --runtime python3.9 ^
    --handler lambda_function.lambda_handler ^
    --role arn:aws:iam::000000000000:role/lambda-role ^
    --zip-file fileb://%ZIP_FILE%

echo --- 6. Esperando o Lambda instalar (boto3)... (15 segundos) ---
timeout /t 15

echo --- 7. Atualizando Timeout do Lambda para 30s ---
%AWSLOCAL_CMD% lambda update-function-configuration --function-name %FUNCAO_LAMBDA% --timeout 30

echo --- 8. Configurando o Gatilho S3 -> Lambda ---
%AWSLOCAL_CMD% s3api put-bucket-notification-configuration ^
    --bucket %BUCKET_ENTRADA% ^
    --notification-configuration file://notification.json

echo --- 9. Limpando o arquivo zip ---
del %ZIP_FILE%

echo.
echo --- Ambiente LocalStack configurado com sucesso! ---
