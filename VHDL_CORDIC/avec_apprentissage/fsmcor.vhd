----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 22.04.2026 08:53:40
-- Design Name: 
-- Module Name: fsmcor - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity fsmcor is
    Port ( clk           : in  std_logic;
        reset         : in  std_logic;
        data_rx       : in  std_logic_vector(7 downto 0);
        data_rx_en    : in  std_logic;

        sample_a      : out std_logic;
        sample_b      : out std_logic;
        sample_y      : out std_logic;
        sample_valid  : out std_logic;
        mode_training : out std_logic );
end fsmcor;

architecture Behavioral of fsmcor is

type state_type is (IDLE, LATCH, OUTPUT);
signal state : state_type := IDLE;

signal data_reg : std_logic_vector(7 downto 0);

begin

process(clk, reset)
begin
    if reset = '1' then
        state <= IDLE;
        sample_valid <= '0';
        data_reg <= (others => '0');

    elsif rising_edge(clk) then

        -- par défaut
        sample_valid <= '0';

        case state is

            -- attente d'un byte UART
            when IDLE =>
                if data_rx_en = '1' then
                    state <= LATCH;
                end if;

            -- capture du byte
            when LATCH =>
                data_reg <= data_rx;
                state <= OUTPUT;

            when OUTPUT =>
                sample_a      <= data_reg(0);
                sample_b      <= data_reg(1);
                sample_y      <= data_reg(2);
                mode_training <= data_reg(3);

                sample_valid  <= '1';  

                state <= IDLE;

        end case;
    end if;
end process;

end Behavioral;
