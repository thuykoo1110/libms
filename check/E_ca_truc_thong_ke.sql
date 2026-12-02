USE libms;
GO

-- CA_TRUC
ALTER TABLE CA_TRUC
    ADD CONSTRAINT chk_ca_truc_ten_ca
    CHECK (ten_ca IN ('sáng', 'chiều', 'tối'));

ALTER TABLE CA_TRUC
    ADD CONSTRAINT chk_ca_truc_gio
    CHECK (gio_ket_thuc > gio_bat_dau);

GO
