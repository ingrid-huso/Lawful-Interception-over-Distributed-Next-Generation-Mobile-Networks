from Crypto.Protocol.KDF import PBKDF2
from Crypto.Hash import SHA512
from Crypto.Random import get_random_bytes
from tate_bilinear_pairing import eta, ecc
from Crypto.Cipher import AES
from kgc import sign_id
from funzioni import * 

def nodoA_key(r1, r2, idA, idB):
    eta.init(151)
    g = ecc.gen()

    s_hid = sign_id(idA)    #node A signature
    v = v_dev(r1, r2)       #derivation function from r1 and r2
    vs_hid = ecc.scalar_mult(v, s_hid)      #Pa = v * MH(idA)
    #print (vs_hid)

    h_idb = id_to_point(idB)                #H(idB) Hash node B's id
    #print (h_idb)

    ka = pairing(vs_hid, h_idb)            #K = e(Pa, H(idB))
    #print (ka)
    
    kab, kab_files = pairing_to_key(ka)    
    print(f"The UE keys are: {kab} (VoIP), {kab_files} (files)")
    return kab, kab_files

#################################
# VoiP
################################
#    kab = pairing_to_key(ka)
#    return kab
