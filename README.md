# AGTEC ERP (Starter)

Pacote **starter** para subir rapidamente:
- API (NestJS + Prisma + PostgreSQL)
- ERP (Next.js)
- Docker Compose (db + api + erp)
- Instalador para VPS Ubuntu (NGINX + SSL + deploy)

## Domínios
- API: https://api.agtec.site/health
- ERP: https://erp.agtec.site

## Subir no GitHub (SEM Git)
1. Crie um repositório no GitHub chamado **agtec-erp**
2. Clique em **Add file → Upload files**
3. Arraste **todo o conteúdo** deste pacote
4. Clique em **Commit changes**

## Instalar na VPS (1 comando)
Depois que o repositório estiver no GitHub, edite no arquivo `install-agtec.sh`:
- Troque `SEUUSUARIO` pelo seu usuário do GitHub

Na VPS:
```bash
curl -sL https://raw.githubusercontent.com/SEUUSUARIO/agtec-erp/main/install-agtec.sh | bash
```

## Deploy (atualização)
Na VPS:
```bash
cd /var/www/agtec
bash scripts/deploy.sh
```
