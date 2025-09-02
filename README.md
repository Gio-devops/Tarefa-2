# Projeto DevOps - API CloudFit

## 🎯 Objetivo do Projeto

Este projeto implementa uma infraestrutura como código (IaC) e um pipeline de CI/CD para uma API REST simples chamada **CloudFit**. O objetivo é criar um ambiente automatizado, escalável e replicável na nuvem (AWS) para hospedar a aplicação, seguindo as melhores práticas de DevOps.

## 🛠️ Tecnologias Utilizadas

- **Aplicação:** Python com Flask
- **Infraestrutura como Código (IaC):** Terraform
- **Provedor Cloud:** AWS (Amazon Web Services)
- **CI/CD:** GitHub Actions

---

## 🚀 Como Rodar Localmente

### Pré-requisitos

- Python 3.8+ e Pip
- Terraform 1.0+
- Conta na AWS com credenciais configuradas ([Configure a AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-files.html))

### Rodando a Aplicação

1.  **Navegue até o diretório da aplicação:**
    ```bash
    cd app
    ```

2.  **Instale as dependências:**
    ```bash
    pip install -r requirements.txt
    ```

3.  **Execute a API:**
    ```bash
    python main.py
    ```
    A API estará disponível em `http://127.0.0.1:5000/status`.

### Provisionando a Infraestrutura na AWS

1.  **Navegue até o diretório do Terraform:**
    ```bash
    cd terraform
    ```

2.  **Inicialize o Terraform:**
    ```bash
    terraform init
    ```

3.  **Planeje a infraestrutura (passo opcional para visualizar as mudanças):**
    ```bash
    terraform plan
    ```

4.  **Aplique a configuração para criar os recursos:**
    ```bash
    terraform apply
    ```
    Digite `yes` quando solicitado. Ao final, o IP público da instância será exibido.

5.  **Para destruir a infraestrutura (e não gerar custos):**
    ```bash
    terraform destroy
    ```

---

## 🏛️ Como Funciona a Infraestrutura (Terraform)

A infraestrutura é definida de forma declarativa na pasta `terraform/`:

1.  **Provedor:** `main.tf` configura a AWS como provedor cloud.
2.  **AMI (Amazon Machine Image):** Um `data source` busca dinamicamente a imagem mais recente do Ubuntu 20.04 para garantir que a instância esteja sempre atualizada.
3.  **Grupo de Segurança (`aws_security_group`):** Atua como um firewall virtual, liberando a porta `80` para tráfego HTTP (para acessar a API) e a porta `22` para SSH (acesso administrativo).
4.  **Instância EC2 (`aws_instance`):** É a máquina virtual que hospeda a nossa aplicação. Ela utiliza o grupo de segurança criado e executa um script `user_data` na inicialização, que automaticamente:
    - Atualiza os pacotes do sistema.
    - Instala o Git e o Python Pip.
    - Clona o repositório da aplicação.
    - Instala as dependências da aplicação.
    - Inicia o servidor Flask.

---

## 🔄 Como Funciona o CI/CD (GitHub Actions)

O arquivo `.github/workflows/ci-cd.yml` define nosso pipeline de integração e entrega contínua.

1.  **Gatilho (Trigger):** O workflow é acionado automaticamente a cada `push` ou `pull request` para a branch `main`.

2.  **Jobs:** O pipeline é dividido em dois jobs principais:

    - **`build-and-test`**:
      - **Checkout:** Baixa o código do repositório.
      - **Setup Python:** Prepara o ambiente com a versão correta do Python.
      - **Install Dependencies:** Instala as bibliotecas listadas no `app/requirements.txt`.
      - **Run Tests:** Executa os testes automatizados (`pytest app/test_main.py`) para garantir que a aplicação funciona como esperado.

    - **`deploy` (Simulado)**:
      - **Dependência:** Este job só é executado se o job `build-and-test` for concluído com sucesso.
      - **Simulação:** Imprime mensagens no console que simulam um processo de deploy em um ambiente de produção. Em um cenário real, este job conteria passos para se conectar à instância EC2, baixar a nova versão do código e reiniciar o serviço da aplicação.