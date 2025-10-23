library ieee;
use ieee.std_logic_1164.all;
use work.all;

entity controlador_sem is 
port(
    -- entradas de control
    clk: in std_logic;
    nreset: in std_logic;
    --entradas de sensores y pulsadores
    peaton_1, peaton_2 : in std_logic;  --"1" -> direccion norte sur
    emergencia_1, emergencia_2 : in std_logic;--"2" -> direccion este oeste
    --control del temporizador 
    listo : in std_logic;
    inicio : out std_logic; --hab para el timer
    recarga : out std_logic_vector(5 downto 0); --recarga de tiempo al timer
    --salida de luces 
    luces_1 : out std_logic_vector(1 downto 0);
    luces_2 : out std_logic_vector(1 downto 0)
);
end controlador_sem;
architecture arch of controlador_sem is
    --memoria
    signal est_act, est_sig : std_logic_vector(1 downto o);
    -- salida de luces
    constant verde : std_logic_vector(1 downto 0) := "01";
    constant amarillo : std_logic_vector(1 downto 0) := "11";
    constant rojo : std_logic_vector(1 downto 0) := "10";
    --tiempos
    constant t_10s : std_logic_vector(5 downto 0) :="000101";
    constant t_50s : std_logic_vector(5 downto 0) := "110001";
    --estados
    constant verde_1    : std_logic_vector(3 downto 0) := "0000";
    constant amarillo_1 : std_logic_vector(3 downto 0) := "0001";
    constant verde_a1   : std_logic_vector(3 downto 0) := "0010";
    constant emer_1     : std_logic_vector(3 downto 0) := "0011";
    constant cancela_1  : std_logic_vector(3 downto 0) := "0100";
    constant verde_2    : std_logic_vector(3 downto 0) := "0101";
    constant amarillo_2 : std_logic_vector(3 downto 0) := "0110";
    constant verde_a2   : std_logic_vector(3 downto 0) := "0111";
    constant emer_2     : std_logic_vector(3 downto 0) := "1000";
    constant cancela_2  : std_logic_vector(3 downto 0) := "1001";
begin
-- registro
    memoria_est : process(clk)
    begin
        if rising_edge(clk) then
            est_act <= est_sig;
        end if;
    end process;
--logica del estado siguiente 
les : process(all)
begin
    est_sig <= est_act;
    inicio <= 0;
    recarga <= "000000";
    rst <= '0',
 case est_act is
    when verde_1 =>
     recarga <= t_50s;
     inicio <= '1';
     if listo and not peaton_1 and not emergencia_1 then 
        est_sig <= amarillo_1;
        elsif listo and peaton_1 then
            est_sig <= verde_a1;
        elsif emergencia_1 then
            est_sig <= emer_1;
        elsif emergencia_2 and not emergencia_1 and not peaton_1 then
            est_sig <= cancela_1;
     end if;
    when verde_a1 =>
     recarga <= t_50s;
     inicio <= '1';
     if listo then
        est_sig <= amarillo_1;
     end if;
    when amarillo_1 =>
     recarga <= t_10s;
     inicio <= '1';
     if listo then 
        est_sig <= verde_2;
        elsif emergencia_1 then
            sig_est <= emer_1;
     end if;
    when emer_1 =>
     rst <= '1';
     incio <= '0'; --no esta habilitado el contador
     if not emergencia_1 then
        est_sig <= amarillo_1; -- en otro caso se mantiene en estado por defecto
     end if ;
    when cancela_1 =>
    rst <= '1'; --reset del contador
    when verde_2 =>
     recarga <= t_50s;
     inicio <= '1';
     if listo and not peaton_2 and not emergencia_2 then 
        est_sig <= amarillo_2;
        elsif listo and peaton_2 then
            est_sig <= verde_a2;
        elsif emergergencia_2 then
            est_sig <= emer_2;
        elsif emergencia 1 and not emergencia_2 and not peaton_2 then
            est_sig <= cancela_2;
     end if;
    when verde_a2 =>
     recarga <= t_50s;
     inicio <= '1';
     if listo then
        est_sig <= amarillo_2;
     end if ;
    when amarillo_2 =>
     recarga <= t_10s;
     inicio <= '1';
     if listo then
        est_sig <= verde_1;
        elsif emergencia_2 then
            est_sig <= emer_2;
    end if;
    when emer_2 =>
     rst <= '1';
     inicio <= '0';
     if not emergencia_2 then
        est_sig <= amarillo_2;
     end if ;
    when cancela_2 =>
    rst <= '1'; --reset del contador
    est_sig <= amarillo_2;
    end case;
end process les ;
ls : process(all)
 begin 
 case est_act is
    when verde_1 =>
    luces_1 <= verde;
    luces_2 <= rojo;
    when amarillo_1 =>
    luces_1 <= amarillo;
    luces_2 <= rojo;
    when verde_a1 =>
    luces_1 <= verde;
    luces_2 <= rojo;
    when emer_1 =>
    luces_1 <= verde;
    luces_2 <=rojo;
    when verde_2 =>
    luces_1 <= rojo;
    luces_2 <= verde;
    when amarillo_2 =>
    luces_1 <= rojo;
    luces_2 <= amarillo;
    when verde_a2 =>
    luces_1 <= rojo;
    luces_2 <= verde;
    when emer_1 =>
    luces_1 <= rojo;
    luces_2 <= verde;
 end case ;
 end process ls;
end arch; 