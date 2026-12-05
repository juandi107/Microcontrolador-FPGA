
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity microcontrolador_fpga is
    port (
        CLOCK_50  : in  std_logic;
        SW        : in  std_logic_vector(9 downto 0);
        BUTTON    : in  std_logic_vector(2 downto 0);
        B_externo : in  std_logic_vector(7 downto 0);
        LEDG      : out std_logic_vector(9 downto 0);

        HEX0      : out std_logic_vector(6 downto 0);
        HEX1      : out std_logic_vector(6 downto 0);
        HEX2      : out std_logic_vector(6 downto 0);
        HEX3      : out std_logic_vector(6 downto 0)
    );
end microcontrolador_fpga;

architecture Behavioral of microcontrolador_fpga is

    -- Senales de la ALU
    signal resultado : std_logic_vector(7 downto 0);
    signal banderas  : std_logic_vector(3 downto 0);
    signal selector  : std_logic_vector(2 downto 0);

    -- Entrada Pull-Up
    signal B_in : std_logic_vector(7 downto 0);

    -- Senales de memoria
    signal mem_data  : std_logic_vector(7 downto 0);
    signal mem_write : std_logic;
    signal mem_reset : std_logic;

    -- Puertos de entrada y salida
    signal entrada_io : std_logic_vector(127 downto 0);
    signal salida_io  : std_logic_vector(127 downto 0);

    -- Sincronizacion del pulsador
    signal boton_meta : std_logic := '1';
    signal boton_sync : std_logic := '1';
    signal boton_prev : std_logic := '1';

    -- Visualizacion de memoria
    signal dato_visual : std_logic_vector(7 downto 0);

    signal seg0 : std_logic_vector(6 downto 0);
    signal seg1 : std_logic_vector(6 downto 0);
    signal seg2 : std_logic_vector(6 downto 0);
    signal seg3 : std_logic_vector(6 downto 0);

begin

    -- Inversion Pull-Up
    B_in <= not B_externo;

    -- Seleccion suma o resta
    selector <= "00" & SW(8);

    -- Instancia de la ALU
    U1: entity work.alu
        port map (
            A          => SW(7 downto 0),
            B          => B_in,
            ALU_Sel    => selector,
            ALU_Result => resultado,
            NZVC       => banderas
        );

    -- Sincronizacion del pulsador BUTTON0
    process(CLOCK_50)
    begin
        if rising_edge(CLOCK_50) then
            boton_meta <= BUTTON(0);
            boton_sync <= boton_meta;
            boton_prev <= boton_sync;
        end if;
    end process;

    -- Control de escritura
    mem_write <= SW(9) and SW(8)
                 and boton_prev and not boton_sync;

    -- Reset de puertos
    mem_reset <= BUTTON(1);

    -- Puerto de entrada F0
    entrada_io(7 downto 0) <= B_in;
    entrada_io(127 downto 8) <= (others => '0');

    -- Instancia de la memoria
    U2: entity work.memoria
        port map (
            clock    => CLOCK_50,
            reset    => mem_reset,
            write    => mem_write,
            address  => SW(7 downto 0),
            data_in  => B_in,
            data_out => mem_data,
            port_in  => entrada_io,
            port_out => salida_io
        );

    -- LEDs para la ALU
    process(SW, BUTTON, resultado, banderas)
    begin
        if SW(9) = '0' then

            if BUTTON(0) = '0' then
                LEDG(7 downto 0) <= "0000" & banderas;
            else
                LEDG(7 downto 0) <= resultado;
            end if;

            LEDG(8) <= SW(8);
            LEDG(9) <= not BUTTON(0);

        else

            -- Apagar LEDs memoria
            LEDG <= (others => '0');

        end if;
    end process;

    -- Seleccion del dato de memoria
    process(SW, mem_data, salida_io)
    begin
        if SW(7 downto 4) = "1110" then

            dato_visual <= salida_io(
                to_integer(unsigned(SW(3 downto 0)))*8+7
                downto
                to_integer(unsigned(SW(3 downto 0)))*8
            );

        else

            dato_visual <= mem_data;

        end if;
    end process;

    -- Display 0: parte baja del dato
    D0: entity work.decodificador_7seg
        port map (
            dato => dato_visual(3 downto 0),
            seg  => seg0
        );

    -- Display 1: parte alta del dato
    D1: entity work.decodificador_7seg
        port map (
            dato => dato_visual(7 downto 4),
            seg  => seg1
        );

    -- Display 2: parte baja de la direccion
    D2: entity work.decodificador_7seg
        port map (
            dato => SW(3 downto 0),
            seg  => seg2
        );

    -- Display 3: parte alta de la direccion
    D3: entity work.decodificador_7seg
        port map (
            dato => SW(7 downto 4),
            seg  => seg3
        );

    -- Displays para la memoria
    HEX0 <= seg0 when SW(9) = '1' else "1111111";
    HEX1 <= seg1 when SW(9) = '1' else "1111111";
    HEX2 <= seg2 when SW(9) = '1' else "1111111";
    HEX3 <= seg3 when SW(9) = '1' else "1111111";

end Behavioral;

