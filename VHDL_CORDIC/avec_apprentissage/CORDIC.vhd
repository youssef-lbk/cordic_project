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

entity CORDIC is
  Port (  clk    : in  STD_LOGIC;
          reset  : in  STD_LOGIC;
          rx     : in  STD_LOGIC;
          AN     : out std_logic_vector (7 downto 0);
          seg    : out std_logic_vector (6 downto 0)
          );
end CORDIC;

architecture Behavioral of CORDIC is


signal data_rx : std_logic_vector(7 downto 0);
signal data_rx_en : std_logic;
signal bits : std_logic;
signal cp : std_logic;
signal commande : std_logic_vector(2 downto 0);



signal clk_enable : std_logic;
signal data : std_logic_vector(7 downto 0);
signal sample_a      : std_logic;
signal sample_b      : std_logic;
signal sample_y      : std_logic;
signal sample_valid  : std_logic;
signal mode_training : std_logic;


signal w11_reg, w12_reg, w21_reg, w22_reg : std_logic_vector(17 downto 0);
signal w31_reg, w32_reg, w41_reg, w42_reg : std_logic_vector(17 downto 0);

signal v1_reg, v2_reg, v3_reg, v4_reg : std_logic_vector(17 downto 0);
signal b1_reg, b2_reg, b3_reg, b4_reg, b5_reg : std_logic_vector(17 downto 0);

signal new_w11, new_w12, new_w21, new_w22 : std_logic_vector(17 downto 0);
signal new_w31, new_w32, new_w41, new_w42 : std_logic_vector(17 downto 0);

signal new_v1, new_v2, new_v3, new_v4 : std_logic_vector(17 downto 0);
signal new_b1, new_b2, new_b3, new_b4, new_b5 : std_logic_vector(17 downto 0);

signal a1_sig, a2_sig, a3_sig, a4_sig : std_logic_vector(17 downto 0);

signal out_s : std_logic_vector (17 downto 0);
signal out_s_nn  : std_logic;
signal ce_out_nn : std_logic;



begin


data <= (sample_a & sample_b & sample_y & mode_training & '0' & '0' & '0' & out_s_nn);
    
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
      
-- UUT réseau forward

MLXOR : entity work.xorxor_calc_app
port map(
    clk        => clk,
    reset_x    => reset,
    clk_enable => '1',

    in_a => sample_a,
    in_b => sample_b,

    w11 => w11_reg,
    w12 => w12_reg,
    w21 => w21_reg,
    w22 => w22_reg,
    w31 => w31_reg,
    w32 => w32_reg,
    w41 => w41_reg,
    w42 => w42_reg,

    v1 => v1_reg,
    v2 => v2_reg,
    v3 => v3_reg,
    v4 => v4_reg,

    b1 => b1_reg,
    b2 => b2_reg,
    b3 => b3_reg,
    b4 => b4_reg,
    b5 => b5_reg,

    ce_out => ce_out_nn,
    out_s  => out_s,
    out_test => out_s_nn,
    a1 => a1_sig,
    a2 => a2_sig,
    a3 => a3_sig,
    a4 => a4_sig
);  

-- UUT apprentissage

APP : entity work.mlmach_learning
port map(
    v1 => v1_reg,
    v2 => v2_reg,
    v3 => v3_reg,
    v4 => v4_reg,

    b5 => b5_reg,

    a1 => a1_sig,
    a2 => a2_sig,
    a3 => a3_sig,
    a4 => a4_sig,

    y_pred => out_s,
    y_port => sample_y,

    x1 => sample_a,
    x2 => sample_b,

    w11 => w11_reg,
    w12 => w12_reg,
    w21 => w21_reg,
    w22 => w22_reg,
    w31 => w31_reg,
    w32 => w32_reg,
    w41 => w41_reg,
    w42 => w42_reg,

    b1 => b1_reg,
    b2 => b2_reg,
    b3 => b3_reg,
    b4 => b4_reg,

    new_v1 => new_v1,
    new_v2 => new_v2,
    new_v3 => new_v3,
    new_v4 => new_v4,
    new_b5 => new_b5,

    new_w11 => new_w11,
    new_w12 => new_w12,
    new_w21 => new_w21,
    new_w22 => new_w22,
    new_w31 => new_w31,
    new_w32 => new_w32,
    new_w41 => new_w41,
    new_w42 => new_w42,

    new_b1 => new_b1,
    new_b2 => new_b2,
    new_b3 => new_b3,
    new_b4 => new_b4
);

process(clk)
begin
    if rising_edge(clk) then
        if reset = '1' then
            w11_reg <= std_logic_vector(to_signed(10, 18));
            w12_reg <= std_logic_vector(to_signed(-8, 18));
            w21_reg <= std_logic_vector(to_signed(-12, 18));
            w22_reg <= std_logic_vector(to_signed(9, 18));
            w31_reg <= std_logic_vector(to_signed(7, 18));
            w32_reg <= std_logic_vector(to_signed(-10, 18));
            w41_reg <= std_logic_vector(to_signed(-6, 18));
            w42_reg <= std_logic_vector(to_signed(11, 18));

            v1_reg <= std_logic_vector(to_signed(8, 18));
            v2_reg <= std_logic_vector(to_signed(-9, 18));
            v3_reg <= std_logic_vector(to_signed(12, 18));
            v4_reg <= std_logic_vector(to_signed(-7, 18));

            b1_reg <= std_logic_vector(to_signed(3, 18));
            b2_reg <= std_logic_vector(to_signed(-3, 18));
            b3_reg <= std_logic_vector(to_signed(2, 18));
            b4_reg <= std_logic_vector(to_signed(-2, 18));
            b5_reg <= std_logic_vector(to_signed(0, 18));

        elsif sample_valid = '1' and mode_training = '1' then

            w11_reg <= new_w11;
            w12_reg <= new_w12;
            w21_reg <= new_w21;
            w22_reg <= new_w22;
            w31_reg <= new_w31;
            w32_reg <= new_w32;
            w41_reg <= new_w41;
            w42_reg <= new_w42;

            v1_reg <= new_v1;
            v2_reg <= new_v2;
            v3_reg <= new_v3;
            v4_reg <= new_v4;

            b1_reg <= new_b1;
            b2_reg <= new_b2;
            b3_reg <= new_b3;
            b4_reg <= new_b4;
            b5_reg <= new_b5;

        end if;
    end if;
end process;


end Behavioral;
