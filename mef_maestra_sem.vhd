library ieee;
use ieee.std_logic_1164.all;
use work.all;
-- cambiar nombre a controlador de semaforo, hacer tb
entity mef_maestra_sem is
    port(
        clk, nreset : in std_logic;
        eeo, ens, peo, pns : in std_logic;
        --emergencia_1, emergencia_2; peatonal_1, peatonal_2 : in std_logic;
        peor, pnsr : out std_logic;
        listo : in std_logic;
        recarga : out std_logic_vector(5 downto 0);
        luz_eo, luz_ns : out std_logic_vector(2 downto 0)
    );
end mef_maestra_sem;

architecture arch of mef_maestra_sem is
    --estados 
    constant S_INICIO : std_logic_vector(2 downto 0) := "000";
    constant S_CV_EO  : std_logic_vector(2 downto 0) := "001";
    constant S_T_EONS : std_logic_vector(2 downto 0) := "010";
    constant S_CVA_EO : std_logic_vector(2 downto 0) := "011";
    constant S_CV_NS  : std_logic_vector(2 downto 0) := "100";
    constant S_T_NSEO : std_logic_vector(2 downto 0) := "101";
    constant S_CVA_NS : std_logic_vector(2 downto 0) := "110";
   --salida de luces
    constant L_ROJO : std_logic_vector(2 downto 0) := "001";
    constant L_AMARILLO : std_logic_vector(2 downto 0) := "010";
    constant L_VERDE : std_logic_vector(2 downto 0) := "100";
    --timpos
    constant T_10S : std_logic_vector(5 downto 0) := "001010"; --10
    constant T_50S : std_logic_vector(5 DOWNTO 0) := "110010"; --50
    --memoria
    signal est_act, est_sig, est_sig1 : std_logic_vector (2 downto 0);
    
    signal peo_K, pns_k, peo_act, pns_act : std_logic;
    signal recarga: out std_logic_vector (5 downto 0);
    signal listo: in std_logic;
    signal rst: std_logic;

begin
--registro
    memoria_estado: process(clk)
    begin
        if rising_edge(clk) then
            est_act <= est_sig;            
        end if ;
    end process;
--inicio con reset(con multiplexor)
esta_sig1 <= S_INICIO when nreset else
            std_sig;
t1: entity temporizador 
generic map (TWIDTH => 6)
port map (
    clk => clk,
    nreset => rst,
    recarga => recarga,
    listo => listo,
    hab => hab_1hz,
)
--LES (combinacional)
 les: process(all)
 begin
 est_sig <= est_act; --asignacion por defecto para simplificar 
   case est_act is
     when S_INICIO =>
         if listo then 
         est_sig <= S_CV_EO;
         --else 
         --est_sig <= est_act; 
         -- est_sig <= S_INICIO;
         end if;
     when S_CV_EO =>
        if ens then
            est_sig <= S_CV_EO;
        elsif ens then
            est_sig <= S_T_EONS;
        elsif listo and not pns_act then
            est_sig <= S_T_EONS;
        elsif listo and pns_act then
            est_sig <= S_CVA_EO;
        end if;
     WHEN S_T_EONS =>
        if eeo and listo then
            est_sig <= S_CV_EO;
        elsif listo then
            est_sig <= S_CV_NS;
        end if ;
     when S_CVA_EO =>
     when S_CVA_NS =>
     when S_T_NSEO =>
     when S_CVA_NS =>
   end process;
ls : process(all)
begin
    peo_k <= '0';--asigancion por defecto
    pns_k <= '0';
    case est_act is
     when S_INICIO =>
     luz_eo <= L_ROJO;
     luz_ns <= L_ROJO;
     recarga <= T_10S;
     when S_CV_EO =>
     luz_eo <= L_VERDE;
     luz_ns <= L_ROJO;
     recarga <= T_50S;
     when S_T_EONS =>

     when S_CVA_EO =>
     luz_eo <= L_VERDE;
     luz_ns <= L_ROJO;
     recarga <= T_50S;
     pns_k <= '1';
     when S_CV_NS =>
     luz_eo <=
     when S_T_NSEO =>

     when S_CVA_NS =>


--codificador de prioridad
--sintesis logicas de la tabla
eeo <= emergencia_1;
ens <= not emergencia_1 and emergencia_2;
peo <= nor emergencia_1 and not emergencia_2 and peatonal_1;
pns <= nor emergencia_1 and not emergencia_2 and not peatonal_1 and peatonal_2;
end arch;
--registrar pedidods peatonales 
--implemnatdos con ff jk
ffs: process(clk)
begin 
if rising_edge(clk) then
    pns_act <= pns_sig;
    peo_act <= peo_sig;
end if ;
end process;
--logica de ff jk 
--peo -> j
--pns -> k
peo_sig <= '0' when nreset else
    (peo and not peoa_act) or (not peo_K and peo_act);
pns_sig <= '0' when nreset  else
    (pns and not pns_act) or (not pns_K and pns_act);
rst <= '0' when est_sig /= est_act else
    '1';