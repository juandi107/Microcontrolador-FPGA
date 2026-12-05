
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity rom is
    port (
        address  : in  std_logic_vector(7 downto 0);
        clock    : in  std_logic;
        data_out : out std_logic_vector(7 downto 0)
    );
end rom;

architecture Behavioral of rom is

    constant LDA_IMM : std_logic_vector(7 downto 0) := x"86";
    constant STA_DIR : std_logic_vector(7 downto 0) := x"96";
    constant BRA     : std_logic_vector(7 downto 0) := x"20";

    type rom_type is array (0 to 127) of
        std_logic_vector(7 downto 0);

    constant ROM_DATA : rom_type := (
        0 => LDA_IMM,
        1 => x"AA",
        2 => STA_DIR,
        3 => x"E0",
        4 => BRA,
        5 => x"00",
        others => x"00"
    );

begin

    process(clock)
    begin
        if rising_edge(clock) then
            if unsigned(address) < 128 then
                data_out <= ROM_DATA(to_integer(unsigned(address)));
            else
                data_out <= x"00";
            end if;
        end if;
    end process;

end Behavioral;
