----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 09.03.2026 14:26:03
-- Design Name: 
-- Module Name: UART - Behavioral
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

entity UART is
  Port (  clk    : in  STD_LOGIC;
          reset  : in  STD_LOGIC;
          rx     : in  STD_LOGIC;
          AN     : out std_logic_vector (7 downto 0);
          seg    : out std_logic_vector (6 downto 0)
          );
end UART;

architecture Behavioral of UART is


signal data_rx : std_logic_vector(7 downto 0);
signal data_rx_en : std_logic;
signal bits : std_logic;
signal cp : std_logic;
signal commande : std_logic_vector(2 downto 0);
signal in_a : std_logic;
signal in_b : std_logic;
signal out_s : std_logic;
signal ce_out : std_logic;
signal clk_enable : std_logic;
signal data : std_logic_vector(7 downto 0);
signal sample_a      : std_logic;
signal sample_b      : std_logic;
signal sample_y      : std_logic;
signal sample_valid  : std_logic;
signal mode_training : std_logic;

begin


data <= (sample_a & sample_b & sample_y & mode_training & '0' & '0' & '0' & out_s);
    
parser : entity work.fsmcor
port map(
    clk => clk,
    reset => reset,
    data_rx => data_rx,
    data_rx_en => data_rx_en,

    sample_a => sample_a,
    sample_b => sample_b,
    sample_y => sample_y,
    mode_training => mode_training,
    sample_valid => sample_valid
);
    
receiver : ENTITY work.uart_recv_generic
	PORT MAP(
		reset => reset,
		clk   => clk,
         rx   => rx,
        dout   => data_rx,
        den   => data_rx_en
     );

mod8 : ENTITY work.mod8
	PORT MAP(
		reset => reset,
		clock   => clk,
        AN   => AN,
        cp   => cp,
        sortie   => commande
     );

mux8 : ENTITY work.mux8
	PORT MAP(
        seg   => seg,
        data => data,
        commande   => commande
     );
     
gest_freq : ENTITY work.gest_freq
    PORT MAP(
        CLOCK => clk,
        RESET => reset,
        cp => cp
      );
      
my_ml : ENTITY work.xor_calc
    PORT MAP(
        clk => clk,
        clk_enable => '1',
        reset_x => reset,
        in_a => sample_a,
        in_b => sample_b,
        out_s => out_s,
        ce_out => ce_out
        );    


end Behavioral;
