
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity memoria is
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
end memoria;

architecture Behavioral of memoria is

    signal rom_data  : std_logic_vector(7 downto 0);
    signal ram_data  : std_logic_vector(7 downto 0);
    signal io_data   : std_logic_vector(7 downto 0);

    signal ram_en    : std_logic;

begin

    -- Habilitacion de la RAM

    ram_en <= '1' when unsigned(address) >= 128
                  and unsigned(address) <= 223
              else '0';

    -- Instancia de la ROM

    U1: entity work.rom
        port map (
            clock    => clock,
            address  => address,
            data_out => rom_data
        );

    -- Instancia de la RAM

    U2: entity work.ram
        port map (
            clock    => clock,
            EN       => ram_en,
            write    => write,
            address  => address,
            data_in  => data_in,
            data_out => ram_data
        );

    -- Instancia de los puertos

    U3: entity work.port_io
        port map (
            clock    => clock,
            reset    => reset,
            write    => write,
            address  => address,
            data_in  => data_in,
            data_out => io_data,
            port_in  => port_in,
            port_out => port_out
        );

    -- Multiplexor de salida

    process(address, rom_data, ram_data, io_data)
    begin

        if unsigned(address) <= 127 then

            data_out <= rom_data;

        elsif unsigned(address) <= 223 then

            data_out <= ram_data;

        elsif unsigned(address) >= 240 then

            data_out <= io_data;

        else

            data_out <= x"00";

        end if;

    end process;

end Behavioral;
