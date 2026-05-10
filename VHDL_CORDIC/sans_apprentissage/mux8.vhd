----------------------------------------------------------------------------------
-- Company:
-- Engineer:
--
-- Create Date: 09/16/2025 04:46:34 PM
-- Design Name:
-- Module Name: mux8 - Behavioral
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

entity mux8 is
    Port ( commande : in STD_LOGIC_VECTOR (2 downto 0);
           data : in STD_LOGIC_VECTOR (7 downto 0);
           seg : out STD_LOGIC_VECTOR (6 downto 0) );
end mux8;

architecture Behavioral of mux8 is

begin
process(commande,data)
begin

    case commande is  
        when "000" => if data(0) = '0' then
                            seg <= "0000001"; -- affiche 0
                        else
                            seg <= "1001111"; -- affiche 1
                        end if;
        when "001" => if data(1) = '0' then
                            seg <= "0000001"; -- affiche 0
                        else
                            seg <= "1001111"; -- affiche 1
                        end if ;
        when "010" => if data(2) = '0' then
                            seg <= "0000001"; -- affiche 0
                        else
                            seg <= "1001111"; -- affiche 1
                        end if ;
        when "011" => if data(3) = '0' then
                            seg <= "0000001"; -- affiche 0
                        else
                            seg <= "1001111"; -- affiche 1
                        end if ;
        when "100" => if data(4) = '0' then
                            seg <= "0000001"; -- affiche 0
                        else
                            seg <= "1001111"; -- affiche 1
                        end if ;
        when "101" => if data(5) = '0' then
                            seg <= "0000001"; -- affiche 0
                        else
                            seg <= "1001111"; -- affiche 1
                        end if;
        when "110" => if data(6) = '0' then
                            seg <= "0000001"; -- affiche 0
                        else
                            seg <= "1001111"; -- affiche 1
                        end if;
        when others => if data(7) = '0' then
                            seg <= "0000001"; -- affiche 0
                        else
                            seg <= "1001111"; -- affiche 1
                        end if;
    end case;
end process;
        

end Behavioral;