module handshaking_duplicate_detector(
    input clk_i,
    input rst_i,
    input req_num_i,
    input [1:0] data_i,
    input wr_i,

    output reg [1:0] data_o,
    output reg req_new_num_o
);
//Tempory-memory
reg [1:0] temp_mem;

//Memory-Bank:
reg [1:0] mem [0:3];

//Explode-bank:
wire [1:0] mem_0 = mem[0];
wire [1:0] mem_1 = mem[1];
wire [1:0] mem_2 = mem[2];
wire [1:0] mem_3 = mem[3];

//Validador bi-causal:
reg [3:0] vld;

//Sinal espelho para detecção de mudança de estado:
reg wr_dec;
reg wr_reg;
reg wr_stb;

//Variável para laço for:
integer i;

reg x_state;
reg next_state;
reg rqn;

// FSM-STATES:
localparam APPROVE  = 1'b1;
localparam DECLINE  = 1'b0;

/*
Temos 2 estados em nossa FSM:

o 1* é o Rejeitar número, ocorre sempre que o valor de temp_mem for igual a qualquer número presente na memória
e pede um novo número com req_new_num.

o 2* é o Enviar número, ocorre quando o número de temp_mem é diferente de qualquer número presente na memória,
Neste estado, os bits de validação não podem ser iguais, portanto operação end entre validar e integrantes da memória deve dar falso booleano
e não pede por um novo número com req_new_num.
*/

//------------------------------------------------------------
//Control-Path:
always @(*)
    begin 
            req_new_num_o = rqn & req_num_i;
    /*------------------------------------------------------------
                    Estado REJEITADO:
------------------------------------------------------------*/
        if  (
            (vld[0] && data_i==mem[0])  ||
            (vld[1] && data_i==mem[1])  ||
            (vld[2] && data_i==mem[2])  ||
            (vld[3] && data_i==mem[3])
            )

            begin
                next_state = DECLINE;
            end
/*------------------------------------------------------------
                    Estado APROVADO
------------------------------------------------------------*/

        else
            begin
                next_state = APPROVE;
            end
    end


//Determinação do valor de saída:
always @(*)
    begin 
        if(next_state == APPROVE)
            begin
                temp_mem = data_i;
            end
        else
            begin
                temp_mem = temp_mem;
            end
    end


//------------------------------------------------------------
//Data-path:
//------------------------------------------------------------

//Cria o sinal detector de borda em write, evitando bugs de botão pressionado incrementa pra sempre:
always@(posedge clk_i or negedge rst_i)
    begin
        if(!rst_i)
            begin
                wr_reg <= 0;
                wr_dec <= 0;
            end
        else
            begin
                wr_reg <= wr_i;
                //wr_dec <= (~wr_reg) & wr_i;
                wr_dec <= wr_reg ^ wr_i;
            end
    end

//Controlador do shift e req:
always@(posedge clk_i or negedge rst_i)
    begin
        if(!rst_i)
            begin
                //Reinicia a memória inteira:   
                for (i=0; i<4; i=i+1)   mem[i] <= 2'b00;
                                        vld <= 4'b0000;
            end
        else
            begin
                if(next_state == APPROVE)
                    begin
                        //Se wr_dec for 1, gravamos o dado
                        if(wr_dec)
                        begin
                            //Operação de shift:
                            mem[0] <= temp_mem;
                            mem[1] <= mem[0];
                            mem[2] <= mem[1];
                            mem[3] <= mem[2];

                            vld[0] <= 1'b1;
                            vld[1] <= vld[0];
                            vld[2] <= vld[1];
                            vld[3] <= vld[2];

                            //Envio:
                            data_o          <= temp_mem;
                            rqn             <= 0;
                            wr_stb          <= 1;
                        end
                        else
                        //Senão for 1, aguarda novos dados:
                            begin
                            //Apenas mantém parado
                            mem[0] <= mem[0];
                            mem[1] <= mem[1];
                            mem[2] <= mem[2];
                            mem[3] <= mem[3];

                            vld[0] <= vld[0];
                            vld[1] <= vld[1];
                            vld[2] <= vld[2];
                            vld[3] <= vld[3];

                            //Envio:
                            data_o          <= x_state;
                            rqn             <= 0;
                            wr_stb          <= 0;
                            end
                        end
                else
                    begin
                        mem[0] <= mem[0];
                        mem[1] <= mem[1];
                        mem[2] <= mem[2];
                        mem[3] <= mem[3];

                        vld[0] <= vld[0];
                        vld[1] <= vld[1];
                        vld[2] <= vld[2];
                        vld[3] <= vld[3];

                        data_o          <= x_state;
                        rqn             <= 1;
                        wr_stb          <= 0;
                    end
            end
    end

endmodule