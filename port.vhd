
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity port_io is
    port (
        clock    : in  std_logic;
        reset    : in  std_logic;
        write    : in  std_logic;
        address  : in  std_logic_vector(7 downto 0);
        data_in  : in  std_logic_vector(7 downto 0);
        data_out : out std_logic_vector(7 downto 0);
        port_in  : in  std_logic_vector(127 downto 0);
        port_out : out std_logic_vector(127 downto 0)
    );
end port_io;

architecture Behavioral of port_io is

    signal output_reg : std_logic_vector(127 downto 0);

begin

    -- Puertos de salida: E0 hasta EF

    process(clock, reset)
    begin
        if reset = '0' then
            output_reg <= (others => '0');

        elsif rising_edge(clock) then

            for i in 0 to 15 loop

                if address = std_logic_vector(
                    to_unsigned(224 + i, 8))
                    and write = '1' then

                    output_reg(8*i+7 downto 8*i) <= data_in;

                end if;

            end loop;

        end if;
    end process;

    port_out <= output_reg;

    -- Puertos de entrada: F0 hasta FF

    process(address, port_in)
    begin

        data_out <= x"00";

        for i in 0 to 15 loop

            if address = std_logic_vector(
                to_unsigned(240 + i, 8)) then

                data_out <= port_in(8*i+7 downto 8*i);

            end if;

        end loop;

    end process;

end Behavioral;
