# Handshaking Duplicate Detector

## Descrição Geral
O módulo `handshaking_duplicate_detector` implementa um filtro lógico de dados com controle de fluxo para sistemas digitais. Sua função principal é armazenar um histórico dos últimos 4 valores recebidos e impedir a propagação de dados duplicados sequenciais dentro desta janela temporal.

O bloco opera utilizando uma estratégia de *handshaking* simples, onde dados rejeitados (duplicatas) geram um sinal de requisição de novo número (`req_new_num_o`), enquanto dados aprovados são armazenados em um registrador de deslocamento e disponibilizados na saída.

## Interface de Entradas e Saídas (I/O)

| Porta | Direção | Largura | Descrição |
| :--- | :--- | :--- | :--- |
| `clk_i` | Input | 1 bit | Clock do sistema. |
| `rst_i` | Input | 1 bit | Reset ativo em nível baixo (Active Low). Limpa a memória e flags. |
| `req_num_i` | Input | 1 bit | Habilita a lógica de requisição de novos números. |
| `data_i` | Input | 2 bits | Dado de entrada a ser validado. |
| `wr_i` | Input | 1 bit | Sinal de escrita. O módulo opera na detecção de mudança de estado deste sinal (borda). |
| `data_o` | Output | 2 bits | Dado de saída validado e registrado. |
| `req_new_num_o`| Output | 1 bit | Sinalizador de duplicata. Indica que o dado de entrada já existe no histórico e solicita um novo valor. |

## Detalhes de Implementação

### Estrutura de Memória
O módulo utiliza um banco de registradores internos (`mem[0:3]`) de 2 bits cada, formando uma fila FIFO de profundidade 4. Um vetor auxiliar `vld` (validação) rastreia quais posições da memória contêm dados válidos para evitar falsos positivos durante a inicialização.

### Máquina de Estados (FSM)
A lógica de controle é baseada em dois estados principais:

1.  **DECLINE (0):**
    * Condição: O dado de entrada (`data_i`) é igual a qualquer valor válido armazenado atualmente na memória (`mem[0]` a `mem[3]`).
    * Ação: O sinal `req_new_num_o` é ativado, solicitando ao transmissor que envie um dado diferente. O estado da memória é preservado.

2.  **APPROVE (1):**
    * Condição: O dado de entrada não possui correspondência no histórico recente.
    * Ação: O dado é considerado válido e preparado para o estágio de escrita.
