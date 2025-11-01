
import json
import boto3
import csv
import io
import os

# --- INÖCIO DA CORRE€ÇO DE REDE ---
# For‡a o endpoint para o host do Docker Desktop
endpoint_url = "http://host.docker.internal:4566"

# Passa o endpoint correto para o boto3
s3_client = boto3.client('s3', endpoint_url=endpoint_url)
dynamodb_client = boto3.client('dynamodb', endpoint_url=endpoint_url)
# --- FIM DA CORRE€ÇO DE REDE ---

TABLE_NAME = 'Clientes'
PROCESSED_BUCKET = 'bucket-processados'

def lambda_handler(event, context):
    print("Evento recebido:", json.dumps(event))

    record = event['Records'][0]
    source_bucket = record['s3']['bucket']['name']
    source_key = record['s3']['object']['key']

    print(f"Processando arquivo: {source_key} do bucket: {source_bucket}")

    try:
        response = s3_client.get_object(Bucket=source_bucket, Key=source_key)
        content = response['Body'].read().decode('utf-8')

        csv_file = io.StringIO(content)
        reader = csv.reader(csv_file)

        header = next(reader)
        print(f"Cabecalho: {header}") # <-- CORRIGIDO

        processed_count = 0
        error_count = 0

        for row in reader:
            if len(row) == 3 and '@' in row[1]:
                try:
                    nome, email, telefone = row

                    dynamodb_client.put_item(
                        TableName=TABLE_NAME,
                        Item={
                            'email': {'S': email},
                            'nome': {'S': nome},
                            'telefone': {'S': telefone}
                        }
                    )
                    processed_count += 1
                except Exception as e:
                    print(f"Erro ao salvar no DynamoDB: {e}")
                    error_count += 1
            else:
                print(f"Linha invalida: {row}") # <-- CORRIGIDO
                error_count += 1

        print(f"Processamento concluido. Validos: {processed_count}, Invalidos: {error_count}") # <-- CORRIGIDO

        copy_source = {'Bucket': source_bucket, 'Key': source_key}
        s3_client.copy_object(
            CopySource=copy_source,
            Bucket=PROCESSED_BUCKET,
            Key=source_key
        )

        s3_client.delete_object(Bucket=source_bucket, Key=source_key)

        print(f"Arquivo {source_key} movido para {PROCESSED_BUCKET}")

        return {
            'statusCode': 200,
            'body': json.dumps('Processamento concluido com sucesso!') # <-- CORRIGIDO
        }

    except Exception as e:
        print(f"Erro geral: {e}")
        return {
            'statusCode': 500,
            'body': json.dumps(f'Erro no processamento: {str(e)}')
        }
