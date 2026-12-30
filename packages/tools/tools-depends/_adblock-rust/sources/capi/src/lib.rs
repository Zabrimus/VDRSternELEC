// SPDX-License-Identifier: MPL-2.0
//! C interface of adblock-rust, see include/adblock.h.
#![allow(clippy::missing_safety_doc)]

use std::collections::HashSet;
use std::ffi::{c_char, CStr, CString};
use std::panic::{catch_unwind, AssertUnwindSafe};
use std::{ptr, slice};

use adblock::lists::{FilterSet, ParseOptions};
use adblock::request::Request;
use adblock::resources::Resource;
use adblock::Engine;

#[repr(C)]
pub struct AdblockResult {
    block: bool,
    important: bool,
    exception: bool,
    redirect: *mut c_char,
    rewritten_url: *mut c_char,
}

impl AdblockResult {
    const EMPTY: Self = Self {
        block: false,
        important: false,
        exception: false,
        redirect: ptr::null_mut(),
        rewritten_url: ptr::null_mut(),
    };
}

/// A panic must not leave the library, it would abort the whole program.
fn guard<T>(default: T, f: impl FnOnce() -> Option<T>) -> T {
    catch_unwind(AssertUnwindSafe(f)).ok().flatten().unwrap_or(default)
}

unsafe fn to_str<'a>(s: *const c_char) -> Option<&'a str> {
    if s.is_null() {
        return None;
    }
    unsafe { CStr::from_ptr(s) }.to_str().ok()
}

unsafe fn to_slice<'a>(data: *const u8, len: usize) -> Option<&'a [u8]> {
    if len == 0 {
        return Some(&[]);
    }
    if data.is_null() {
        return None;
    }
    Some(unsafe { slice::from_raw_parts(data, len) })
}

fn to_c(s: String) -> *mut c_char {
    CString::new(s).map_or(ptr::null_mut(), CString::into_raw)
}

#[no_mangle]
pub unsafe extern "C" fn adblock_engine_new(rules: *const c_char, rules_len: usize) -> *mut Engine {
    guard(ptr::null_mut(), || {
        let rules = std::str::from_utf8(unsafe { to_slice(rules.cast(), rules_len) }?).ok()?;
        let mut set = FilterSet::new(false);
        set.add_filter_list(rules.to_owned(), ParseOptions::default());
        Some(Box::into_raw(Box::new(Engine::new_with_filter_set(set))))
    })
}

#[no_mangle]
pub unsafe extern "C" fn adblock_engine_deserialize(data: *const u8, data_len: usize) -> *mut Engine {
    guard(ptr::null_mut(), || {
        let mut engine = Engine::default();
        engine.deserialize(unsafe { to_slice(data, data_len) }?).ok()?;
        Some(Box::into_raw(Box::new(engine)))
    })
}

#[no_mangle]
pub unsafe extern "C" fn adblock_engine_serialize(engine: *const Engine, data_len: *mut usize) -> *mut u8 {
    guard(ptr::null_mut(), || {
        let engine = unsafe { engine.as_ref() }?;
        let data_len = unsafe { data_len.as_mut() }?;
        let data = engine.serialize().into_boxed_slice();
        *data_len = data.len();
        Some(Box::into_raw(data).cast())
    })
}

#[no_mangle]
pub unsafe extern "C" fn adblock_engine_free(engine: *mut Engine) {
    if !engine.is_null() {
        guard((), || {
            drop(unsafe { Box::from_raw(engine) });
            Some(())
        })
    }
}

#[no_mangle]
pub unsafe extern "C" fn adblock_engine_use_resources(engine: *mut Engine, json: *const c_char) -> bool {
    guard(false, || {
        let engine = unsafe { engine.as_mut() }?;
        let resources: Vec<Resource> = serde_json::from_str(unsafe { to_str(json) }?).ok()?;
        engine.use_resources(resources);
        Some(true)
    })
}

#[no_mangle]
pub unsafe extern "C" fn adblock_engine_check(
    engine: *const Engine,
    url: *const c_char,
    source_url: *const c_char,
    request_type: *const c_char,
    method: *const c_char,
    result: *mut AdblockResult,
) -> bool {
    if !result.is_null() {
        unsafe { result.write(AdblockResult::EMPTY) };
    }

    guard(false, || {
        let engine = unsafe { engine.as_ref() }?;
        let method = if method.is_null() { "GET" } else { unsafe { to_str(method) }? };
        let request = Request::new(
            unsafe { to_str(url) }?,
            unsafe { to_str(source_url) }?,
            unsafe { to_str(request_type) }?,
            method,
        )
        .ok()?;

        let found = engine.check_network_request(&request);
        let block = found.should_block();
        if !result.is_null() {
            let details = AdblockResult {
                block,
                important: found.important,
                exception: found.exception.is_some(),
                redirect: found.redirect.map_or(ptr::null_mut(), to_c),
                rewritten_url: found.rewritten_url.map_or(ptr::null_mut(), to_c),
            };
            unsafe { result.write(details) };
        }
        Some(block)
    })
}

#[no_mangle]
pub unsafe extern "C" fn adblock_engine_cosmetic_resources(engine: *const Engine, url: *const c_char) -> *mut c_char {
    guard(ptr::null_mut(), || {
        let engine = unsafe { engine.as_ref() }?;
        let resources = engine.url_cosmetic_resources(unsafe { to_str(url) }?);
        serde_json::to_string(&resources).ok().map(to_c)
    })
}

#[no_mangle]
pub unsafe extern "C" fn adblock_engine_hidden_selectors(
    engine: *const Engine,
    classes: *const c_char,
    ids: *const c_char,
    exceptions: *const c_char,
) -> *mut c_char {
    guard(ptr::null_mut(), || {
        let engine = unsafe { engine.as_ref() }?;
        let classes: Vec<String> = serde_json::from_str(unsafe { to_str(classes) }?).ok()?;
        let ids: Vec<String> = serde_json::from_str(unsafe { to_str(ids) }?).ok()?;
        let exceptions: HashSet<String> = serde_json::from_str(unsafe { to_str(exceptions) }?).ok()?;
        let selectors = engine.hidden_class_id_selectors(classes, ids, &exceptions);
        serde_json::to_string(&selectors).ok().map(to_c)
    })
}

#[no_mangle]
pub unsafe extern "C" fn adblock_result_free(result: *mut AdblockResult) {
    if let Some(result) = unsafe { result.as_mut() } {
        unsafe {
            adblock_string_free(result.redirect);
            adblock_string_free(result.rewritten_url);
        }
        *result = AdblockResult::EMPTY;
    }
}

#[no_mangle]
pub unsafe extern "C" fn adblock_string_free(string: *mut c_char) {
    if !string.is_null() {
        drop(unsafe { CString::from_raw(string) });
    }
}

#[no_mangle]
pub unsafe extern "C" fn adblock_buffer_free(data: *mut u8, data_len: usize) {
    if !data.is_null() {
        drop(unsafe { Box::from_raw(ptr::slice_from_raw_parts_mut(data, data_len)) });
    }
}
