----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 09.03.2026 14:51:24
-- Design Name: 
-- Module Name: gest_freq - Behavioral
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
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity gest_freq is
    Port ( CLOCK : in STD_LOGIC;
           RESET : in STD_LOGIC;
           cp : out std_logic
           );
end gest_freq;

architecture Behavioral of gest_freq is
signal perception : unsigned (15 downto 0);

begin

cpt_perc: process(CLOCK,RESET)
begin
    if(RESET='1') then
        perception <= to_unsigned(0,16);
    elsif(CLOCK'event and CLOCK='1') then
       if(perception = to_unsigned(33333,16)) then
            perception <= to_unsigned(0,16);
        else
            perception <= perception + to_unsigned(1,16);
        end if;
    end if;
end process cpt_perc;

ce_perce: process(perception)
begin
    if(perception=to_unsigned(33333,16))then
        cp<='1';
    else
        cp<='0';
    end if;
end process ce_perce;


end Behavioral;
