
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity alu is
    port (
        A          : in  std_logic_vector(7 downto 0);
        B          : in  std_logic_vector(7 downto 0);
        ALU_Sel    : in  std_logic_vector(2 downto 0);
        ALU_Result : out std_logic_vector(7 downto 0);
        NZVC       : out std_logic_vector(3 downto 0)
    );
end alu;

architecture Behavioral of alu is
begin

    process(A, B, ALU_Sel)

        variable temp   : unsigned(8 downto 0);
        variable result : std_logic_vector(7 downto 0);

        variable N : std_logic;
        variable Z : std_logic;
        variable V : std_logic;
        variable C : std_logic;

    begin

        temp   := (others => '0');
        result := (others => '0');

        N := '0';
        Z := '0';
        V := '0';
        C := '0';

        case ALU_Sel is

            -- SUMA: A + B

            when "000" =>

                temp := ('0' & unsigned(A)) +
                        ('0' & unsigned(B));

                result := std_logic_vector(temp(7 downto 0));

                C := temp(8);

                V := (not (A(7) xor B(7))) and
                     (A(7) xor result(7));

            -- RESTA: A - B

            when "001" =>

                temp := ('0' & unsigned(A)) -
                        ('0' & unsigned(B));

                result := std_logic_vector(temp(7 downto 0));

                C := temp(8);

                V := (A(7) xor B(7)) and
                     (A(7) xor result(7));

            -- OTRAS OPERACIONES

            when others =>

                result := (others => '0');

        end case;

        -- Bandera de negativo

        N := result(7);

        -- Bandera de cero

        if result = x"00" then
            Z := '1';
        else
            Z := '0';
        end if;

        -- Salidas de la ALU

        ALU_Result <= result;

        NZVC <= N & Z & V & C;

    end process;

end Behavioral;
