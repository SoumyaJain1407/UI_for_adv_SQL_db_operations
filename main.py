import streamlit as st
import pandas as pd
from db_func import (
connect_to_db,
get_basic_info,
get_additonal_tables
)

st.sidebar.title(" Inventory Management Dashboard")
option = st.sidebar.radio("Select Option:",["Basic Information","Operational Task"])

st.title("Inventory And Suppl Chain Dashboard")
db = connect_to_db()
cursor = db.cursor(dictionary=True)

if option == "Basic Information":
    st.header("Basic Metrics")
    basic_info = get_basic_info(cursor)

    cols = st.columns(3)
    keys=list(basic_info.keys())

    for i in range(3):
        cols[i].metric(label=[keys[i]], value=basic_info[keys[i]])

    cols = st.columns(3)
    for i in range(3,6):
        cols[i-3].metric(label=[keys[i]], value=basic_info[keys[i]])

    st.divider()

    tables = get_additonal_tables(cursor)
    for labels, data in tables.items():
        st.header(labels)
        df=pd.DataFrame(data)
        st.dataframe(df)
        st.divider()