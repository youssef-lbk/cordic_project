----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 09.03.2026 12:20:05
-- Design Name: 
-- Module Name: mod8 - Behavioral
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

entity mod8 is
    Port ( cp : in STD_LOGIC;
           clock : in STD_LOGIC;
           reset : in STD_LOGIC;
           sortie : out STD_LOGIC_VECTOR (2 downto 0);
           AN : out STD_LOGIC_VECTOR (7 downto 0));
end mod8;

architecture Behavioral of mod8 is

signal cpt : unsigned(2 downto 0);

begin
process(clock,reset)
begin
    if reset = '1' then
        cpt <= "000";
    elsif(clock'event and clock='1')  then
        if cp ='1' then
            if cpt="111" then cpt <= "000";
            else cpt<=cpt+ "001";
            end if;
        end if;
    end if;
    
    end process;
sortie<= std_logic_vector(cpt);

process(cpt)
begin
    case cpt is  
        when "000" => AN <= "11111110";  -- sélection anode 0
        when "001" => AN <= "11111101";  -- anode 1
        when "010" => AN <= "11111011";  -- anode 2
        when "011" => AN <= "11110111";  -- anode 3
        when "100" => AN <= "11101111";  -- anode 4
        when "101" => AN <= "11011111";  -- anode 5
        when "110" => AN <= "10111111";  -- anode 6
        when others => AN <= "01111111";  -- anode 7
        
  
   end case;
end process;
  
        
        
            

end Behavioral;
