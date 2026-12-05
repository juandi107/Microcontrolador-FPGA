
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ram is
    port (
        clock    : in  std_logic;
        EN       : in  std_logic;
        write    : in  std_logic;
        address  : in  std_logic_vector(7 downto 0);
        data_in  : in  std_logic_vector(7 downto 0);
        data_out : out std_logic_vector(7 downto 0)
    );
end ram;

architecture Behavioral of ram is

    type rw_type is array (128 to 223) of
        std_logic_vector(7 downto 0);

    signal RW : rw_type;

begin

    process(clock)
    begin
        if rising_edge(clock) then
            if EN = '1' then
                if unsigned(address) >= 128 and
                   unsigned(address) <= 223 then

                    if write = '1' then
                        RW(to_integer(unsigned(address))) <= data_in;

                    elsif write = '0' then
                        data_out <= RW(to_integer(unsigned(address)));
                    end if;

                end if;
            end if;
        end if;
    end process;

end Behavioral;
