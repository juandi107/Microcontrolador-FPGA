
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity alu_fpga is
    port (
        SW        : in  std_logic_vector(9 downto 0);
        B_externo : in  std_logic_vector(7 downto 0);
        LEDG      : out std_logic_vector(9 downto 0)
    );
end alu_fpga;

architecture Behavioral of alu_fpga is

    signal resultado : std_logic_vector(7 downto 0);
    signal banderas  : std_logic_vector(3 downto 0);
    signal selector  : std_logic_vector(2 downto 0);

    -- Pull-Up
    signal B_in : std_logic_vector(7 downto 0);

begin

    --  entradas Pull-Up
    B_in <= not B_externo;

    -- Seleccion de suma o resta
    selector <= "00" & SW(8);

    -- Conexion con la ALU 
    U1: entity work.alu
        port map (
            A          => SW(7 downto 0),
            B          => B_in,
            ALU_Sel    => selector,
            ALU_Result => resultado,
            NZVC       => banderas
        );

    -- Ver resultado 
    LEDG(7 downto 0) <= resultado
                       when SW(9) = '0'
                       else "0000" & banderas;

    -- Indicadores
    LEDG(8) <= SW(8);
    LEDG(9) <= SW(9);

end Behavioral;
